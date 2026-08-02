import 'package:funet/jarvis/action/action_engine.dart';
import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/orchestrator/agent_orchestrator.dart';
import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/intelligence/decision_engine.dart';
import 'package:funet/jarvis/intelligence/intention_analyzer.dart';
import 'package:funet/jarvis/intelligence/planning_engine.dart';
import 'package:funet/jarvis/intelligence/reasoning_engine.dart';
import 'package:funet/jarvis/intelligence/response_strategy.dart';
import 'package:funet/jarvis/knowledge/public_knowledge.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';
import 'package:funet/jarvis/security/permission_manager.dart';

/// Result of one Intelligence Layer cycle.
class IntelligenceResult {
  const IntelligenceResult({
    required this.intention,
    required this.analysis,
    required this.plan,
    required this.decision,
    required this.message,
    this.agentResult,
    this.actionResult,
    this.published = false,
  });

  final UserIntention intention;
  final SituationAnalysis analysis;
  final IntelligencePlan plan;
  final IntelligenceDecision decision;
  final String message;
  final AgentResult? agentResult;
  final FunetActionResult? actionResult;

  /// Always false unless an explicit confirm API is used later.
  final bool published;

  bool get requiresConfirmation => decision.requiresUserConfirmation;
}

/// Central cognitive coordinator — sits above Core agents/actions.
///
/// Does not replace JarvisCore; may be called from Voice / UI after Core.
class IntelligenceLayer {
  IntelligenceLayer({
    ContextManager? contextManager,
    MemoryManager? memoryManager,
    IntentionAnalyzer? intentionAnalyzer,
    CognitiveReasoningEngine? reasoningEngine,
    PlanningEngine? planningEngine,
    DecisionEngine? decisionEngine,
    ResponseStrategy? responseStrategy,
    AgentOrchestrator? agentOrchestrator,
    JarvisActionEngine? actionEngine,
    PublicKnowledge? publicKnowledge,
    PermissionManager? permissionManager,
    FunetNavigationBridge? navigationBridge,
  })  : _memory = memoryManager ?? MemoryManager(),
        _intentions = intentionAnalyzer ?? IntentionAnalyzer(),
        _reasoning = reasoningEngine ?? CognitiveReasoningEngine(),
        _planning = planningEngine ?? PlanningEngine(),
        _decisions = decisionEngine ?? DecisionEngine(),
        _responses = responseStrategy ?? ResponseStrategy(),
        _publicKnowledge = publicKnowledge ?? PublicKnowledge(),
        _permissions = permissionManager ?? const PermissionManager(),
        _navBridge = navigationBridge ?? RecordingFunetNavigationBridge() {
    _context = contextManager ?? ContextManager(memoryManager: _memory);
    _context.attachMemory(_memory);
    _orchestrator = agentOrchestrator ??
        AgentOrchestrator(
          contextManager: _context,
          memoryManager: _memory,
          permissionManager: _permissions,
        );
    _actions = actionEngine ??
        JarvisActionEngine(
          funetActions: FunetActions(bridge: _navBridge),
        );
  }

  late final ContextManager _context;
  final MemoryManager _memory;
  final IntentionAnalyzer _intentions;
  final CognitiveReasoningEngine _reasoning;
  final PlanningEngine _planning;
  final DecisionEngine _decisions;
  final ResponseStrategy _responses;
  late final AgentOrchestrator _orchestrator;
  late final JarvisActionEngine _actions;
  final PublicKnowledge _publicKnowledge;
  final PermissionManager _permissions;
  final FunetNavigationBridge _navBridge;

  ContextManager get contextManager => _context;
  MemoryManager get memoryManager => _memory;
  AgentOrchestrator get orchestrator => _orchestrator;
  JarvisActionEngine get actionEngine => _actions;
  CognitiveReasoningEngine get reasoningEngine => _reasoning;
  FunetNavigationBridge get navigationBridge => _navBridge;

  /// Full cognitive cycle for one utterance.
  Future<IntelligenceResult> process(
    String utterance, {
    bool allowUserMemory = false,
    ResponseDetail detail = ResponseDetail.short,
  }) async {
    final text = utterance.trim();
    if (_permissions.isSensitiveText(text)) {
      final intention = _intentions.analyze(text);
      final analysis = _reasoning.analyze(intention: intention);
      final plan = _planning.planFor(intention);
      return IntelligenceResult(
        intention: intention,
        analysis: analysis,
        plan: plan,
        decision: const IntelligenceDecision(
          kind: DecisionKind.deny,
          rationale: 'Données sensibles — traitement refusé.',
        ),
        message: 'Je ne peux pas traiter cette demande sensible ici.',
      );
    }

    final previousTarget = _context.conversation.previousTarget ??
        _memory.temporaryMemory.lastTarget;
    final previousUtterance = _context.conversation.lastUtterance;

    _context.observe(text);

    final intention = _intentions.analyze(
      text,
      previousTarget: previousTarget,
      previousUtterance: previousUtterance,
    );

    final analysis = _reasoning.analyze(
      intention: intention,
      previousTarget: previousTarget,
    );
    final plan = _planning.planFor(intention);
    final decision = _decisions.decide(
      intention: intention,
      analysis: analysis,
      plan: plan,
    );

    AgentResult? agentResult;
    FunetActionResult? actionResult;

    // Sensitive publish: never execute.
    if (intention.domain == IntentionDomain.sensitivePublish) {
      final message = _responses.compose(
        intention: intention,
        analysis: analysis,
        plan: plan,
        decision: decision,
        detail: detail,
      );
      _memory.tryPutTemporary('pending_publish_confirm', '1');
      return IntelligenceResult(
        intention: intention,
        analysis: analysis,
        plan: plan,
        decision: decision,
        message: message,
        published: false,
      );
    }

    // Safe navigation / correction may execute via Action Engine.
    if (decision.kind == DecisionKind.proceedSafe &&
        decision.autoExecute &&
        intention.suggestedCommand != null) {
      actionResult =
          await _actions.executeCommand(intention.suggestedCommand!);
      _context.setPreviousAction(
        action: intention.suggestedCommand!.name,
        target: actionResult.targetPage ?? intention.suggestedCommand!.name,
      );
    }

    // Domain capabilities: prepare only — never speak as separate assistants.
    if (intention.suggestedAgent != null &&
        (intention.domain == IntentionDomain.fusion ||
            intention.domain == IntentionDomain.creator ||
            intention.domain == IntentionDomain.social ||
            intention.domain == IntentionDomain.vision)) {
      final seed = intention.rawText.trim().isNotEmpty
          ? intention.rawText
          : _seedUtteranceForAgent(intention);
      agentResult = await _orchestrator.invoke(
        intention.suggestedAgent!,
        seed,
        allowUserMemory: allowUserMemory,
      );
    }

    String? extra;
    if (intention.domain == IntentionDomain.unknown) {
      extra = _publicKnowledge.aboutJarvisShort();
    }

    final message = _responses.compose(
      intention: intention,
      analysis: analysis,
      plan: plan,
      decision: decision,
      detail: detail,
      agentMessage: agentResult?.message ?? extra,
    );

    return IntelligenceResult(
      intention: intention,
      analysis: analysis,
      plan: plan,
      decision: decision,
      message: message,
      agentResult: agentResult,
      actionResult: actionResult,
      published: false,
    );
  }

  /// Explicit confirmation — still does **not** auto-publish in this phase.
  Future<IntelligenceResult> confirmPendingPublish({
    required bool userAccepted,
  }) async {
    _memory.temporaryMemory.remove('pending_publish_confirm');
    if (!userAccepted) {
      return _publishOutcome(
        accepted: false,
        message: 'D\'accord, je ne publie pas.',
      );
    }
    return _publishOutcome(
      accepted: true,
      message:
          'Merci pour la confirmation. La publication sera branchée sur '
          'l\'UI FUNET — rien n\'a été publié automatiquement.',
    );
  }

  IntelligenceResult _publishOutcome({
    required bool accepted,
    required String message,
  }) {
    final intention = UserIntention(
      rawText: '',
      goal: accepted ? 'Publication confirmée (préparation)' : 'Publication annulée',
      domain: IntentionDomain.sensitivePublish,
    );
    return IntelligenceResult(
      intention: intention,
      analysis: SituationAnalysis(
        intention: intention,
        coreIntent: const JarvisIntent(
          kind: JarvisIntentKind.unknown,
          rawText: '',
        ),
        deductions: [
          accepted
              ? 'Confirmation reçue — pas d\'auto-publish.'
              : 'Utilisateur a refusé.',
        ],
        explanation: message,
      ),
      plan: IntelligencePlan(
        objective: intention.goal,
        steps: accepted
            ? const ['Confirmation OK', 'Exécution à brancher sur Publish UI']
            : const ['Ne pas publier'],
      ),
      decision: IntelligenceDecision(
        kind: accepted ? DecisionKind.proposeOnly : DecisionKind.deny,
        rationale: accepted ? 'Confirmé sans auto-publish' : 'Refus utilisateur',
      ),
      message: message,
      published: false,
    );
  }

  String _seedUtteranceForAgent(UserIntention intention) {
    switch (intention.domain) {
      case IntentionDomain.fusion:
        return 'Jarvis crée une Fusion.';
      case IntentionDomain.creator:
        return 'Jarvis donne-moi une idée de publication.';
      case IntentionDomain.social:
        return 'Jarvis, quels contenus sont populaires ?';
      case IntentionDomain.vision:
        return 'Jarvis analyse cette image.';
      default:
        return intention.rawText;
    }
  }
}
