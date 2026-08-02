import 'package:funet/jarvis/action/action_gateway.dart';
import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/core/context_manager.dart';
import 'package:funet/jarvis/core/response_manager.dart';
import 'package:funet/jarvis/engine/action_engine.dart';
import 'package:funet/jarvis/engine/reasoning_engine.dart';
import 'package:funet/jarvis/identity/jarvis_identity.dart';
import 'package:funet/jarvis/intelligence/intelligence_layer.dart';
import 'package:funet/jarvis/intelligence/response_strategy.dart';
import 'package:funet/jarvis/knowledge/internal_knowledge.dart';
import 'package:funet/jarvis/knowledge/public_knowledge.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';
import 'package:funet/jarvis/orchestrator/jarvis_orchestrator.dart';
import 'package:funet/jarvis/security/permission_manager.dart';
import 'package:funet/jarvis/unified/jarvis_capability.dart';
import 'package:funet/jarvis/unified/jarvis_unified_intelligence.dart';

/// Official result of [JarvisCore.interact] — one intelligence, one voice.
class JarvisInteractionResult {
  const JarvisInteractionResult({
    required this.message,
    required this.core,
    this.unified,
    this.capabilitiesUsed = const [],
    this.requiresConfirmation = false,
    this.actionResult,
  });

  final String message;
  final JarvisCoreResponse core;
  final JarvisUnifiedReply? unified;
  final List<JarvisCapability> capabilitiesUsed;
  final bool requiresConfirmation;
  final FunetActionResult? actionResult;

  bool get isPublicSafe => core.isPublicSafe;
  JarvisActionPlan get actionPlan => core.actionPlan;
}

/// Unique entry point for all JARVIS interactions in FUNET.
///
/// Hosts: Identity · Context · Core Reasoning · Unified Intelligence Core ·
/// Orchestrator · Action Gateway. Future suites plug in via the orchestrator —
/// they are **not** built in this foundation step.
class JarvisCore {
  JarvisCore({
    ContextManager? contextManager,
    ReasoningEngine? reasoningEngine,
    ActionEngine? actionEngine,
    MemoryManager? memoryManager,
    PublicKnowledge? publicKnowledge,
    InternalKnowledge? internalKnowledge,
    PermissionManager? permissionManager,
    ResponseManager? responseManager,
    JarvisIdentity? identity,
    ActionGateway? actionGateway,
    JarvisOrchestrator? orchestrator,
    JarvisUnifiedIntelligence? unifiedIntelligence,
    FunetNavigationBridge? navigationBridge,
  })  : identity = identity ?? JarvisIdentity.instance,
        memoryManager = memoryManager ?? MemoryManager(),
        reasoningEngine = reasoningEngine ?? ReasoningEngine(),
        actionEngine = actionEngine ?? ActionEngine(),
        publicKnowledge = publicKnowledge ?? PublicKnowledge(),
        internalKnowledge = internalKnowledge ?? InternalKnowledge(),
        permissionManager = permissionManager ?? const PermissionManager() {
    final memory = this.memoryManager;
    this.contextManager =
        contextManager ?? ContextManager(memoryManager: memory);
    this.contextManager.attachMemory(memory);

    this.responseManager = responseManager ??
        ResponseManager(identity: this.identity);

    final bridge = navigationBridge ?? RecordingFunetNavigationBridge();
    this.actionGateway = actionGateway ??
        ActionGateway(
          preparationEngine: this.actionEngine,
          navigationBridge: bridge,
        );

    final layer = IntelligenceLayer(
      contextManager: this.contextManager,
      memoryManager: memory,
      permissionManager: this.permissionManager,
      publicKnowledge: this.publicKnowledge,
      navigationBridge: bridge,
      actionEngine: this.actionGateway.executionEngine,
    );

    this.unifiedIntelligence = unifiedIntelligence ??
        JarvisUnifiedIntelligence(intelligence: layer);

    this.orchestrator = orchestrator ??
        JarvisOrchestrator(agentOrchestrator: layer.orchestrator);
  }

  late final ContextManager contextManager;
  final ReasoningEngine reasoningEngine;
  final ActionEngine actionEngine;
  final MemoryManager memoryManager;
  final PublicKnowledge publicKnowledge;
  final InternalKnowledge internalKnowledge;
  final PermissionManager permissionManager;
  late final ResponseManager responseManager;
  final JarvisIdentity identity;
  late final ActionGateway actionGateway;
  late final JarvisOrchestrator orchestrator;
  late final JarvisUnifiedIntelligence unifiedIntelligence;

  /// Unified Intelligence Core (reasoning / plan / capability selection).
  IntelligenceLayer get unifiedIntelligenceCore => unifiedIntelligence.layer;

  /// Official unique entry — lightweight Core path, else Unified Intelligence.
  Future<JarvisInteractionResult> interact(
    String text, {
    bool allowUserMemory = false,
    ResponseDetail detail = ResponseDetail.short,
    bool dispatchPreparedAction = false,
  }) async {
    final request = JarvisRequest(text: text);
    final coreResult = await handle(request);

    if (coreResult.intent.kind != JarvisIntentKind.unknown) {
      FunetActionResult? action;
      if (dispatchPreparedAction &&
          coreResult.actionPlan.action != JarvisPreparedAction.none) {
        action = await actionGateway.dispatchPlan(coreResult.actionPlan);
      }
      return JarvisInteractionResult(
        message: identity.speak(coreResult.message),
        core: coreResult,
        capabilitiesUsed: const [
          JarvisCapability.safety,
          JarvisCapability.navigation,
          JarvisCapability.memory,
        ],
        actionResult: action,
      );
    }

    final unified = await unifiedIntelligence.respond(
      text,
      allowUserMemory: allowUserMemory,
      detail: detail,
    );

    final message = identity.speak(unified.message);
    return JarvisInteractionResult(
      message: message,
      core: JarvisCoreResponse(
        message: message,
        intent: JarvisIntent(
          kind: JarvisIntentKind.unknown,
          rawText: text,
          confidence: unified.intelligence.intention.confidence,
        ),
        actionPlan: const JarvisActionPlan(action: JarvisPreparedAction.none),
        isPublicSafe: true,
      ),
      unified: unified,
      capabilitiesUsed: unified.capabilitiesUsed,
      requiresConfirmation: unified.requiresConfirmation,
      actionResult: unified.actionResult,
    );
  }

  /// Lightweight Core cycle (greeting / FAQ / nav prep / deny).
  /// Prefer [interact] for product / voice entry points.
  Future<JarvisCoreResponse> handle(JarvisRequest request) async {
    final ctx = contextManager.forRequest(request);
    contextManager.update(ctx);
    final resolved = contextManager.observe(request.text);

    final analysisText = (resolved.expandedText?.trim().isNotEmpty ?? false)
        ? resolved.expandedText!.trim()
        : request.text;

    final intent = reasoningEngine.analyze(analysisText);

    if (intent.kind == JarvisIntentKind.internalDenied ||
        !permissionManager.mayExposeToUser(intent.kind)) {
      return responseManager.build(
        message: permissionManager.internalDeniedMessage(internalKnowledge),
        intent: intent,
        isPublicSafe: false,
      );
    }

    if (intent.kind == JarvisIntentKind.greeting) {
      memoryManager.tryPutTemporary('last_greeting', '1');
      return responseManager.build(
        message: identity.greeting(),
        intent: intent,
      );
    }

    if (intent.kind == JarvisIntentKind.publicFaq) {
      final faq = publicKnowledge.answerFaq(intent.faqKey) ??
          publicKnowledge.aboutJarvisShort();
      return responseManager.build(message: faq, intent: intent);
    }

    var plan = actionGateway.prepare(intent, analysisText);
    if (plan.action == JarvisPreparedAction.none) {
      plan = _planFromResolvedGoal(resolved.resolvedGoal) ?? plan;
    }

    final closeTarget = _closeTargetFromGoal(resolved.resolvedGoal);
    if (closeTarget != null) {
      return responseManager.build(
        message:
            'Je prépare la fermeture de $closeTarget dans FUNET. '
            'L\'exécution complète sera branchée prochainement.',
        intent: JarvisIntent(
          kind: JarvisIntentKind.navigationPrep,
          rawText: analysisText,
          confidence: 0.75,
        ),
      );
    }

    if ((intent.kind == JarvisIntentKind.navigationPrep ||
            plan.action != JarvisPreparedAction.none) &&
        plan.action != JarvisPreparedAction.none) {
      _rememberPreparedAction(plan);
      return responseManager.build(
        message:
            'Je prépare l\'ouverture demandée dans FUNET. '
            'L\'exécution complète sera branchée prochainement.',
        intent: intent.kind == JarvisIntentKind.navigationPrep
            ? intent
            : JarvisIntent(
                kind: JarvisIntentKind.navigationPrep,
                rawText: analysisText,
                confidence: 0.75,
              ),
        actionPlan: plan,
      );
    }

    return responseManager.build(
      message: identity.unknownHelp(),
      intent: intent,
    );
  }

  String? _closeTargetFromGoal(String? goal) {
    if (goal == null || !goal.startsWith('close_')) return null;
    return goal.substring('close_'.length);
  }

  JarvisActionPlan? _planFromResolvedGoal(String? goal) {
    return switch (goal) {
      'open_chat' =>
        const JarvisActionPlan(action: JarvisPreparedAction.openChat),
      'open_profile' =>
        const JarvisActionPlan(action: JarvisPreparedAction.openProfile),
      _ => null,
    };
  }

  void _rememberPreparedAction(JarvisActionPlan plan) {
    final target = switch (plan.action) {
      JarvisPreparedAction.openHome => 'home',
      JarvisPreparedAction.openChat => 'chat',
      JarvisPreparedAction.openFlow => 'flow',
      JarvisPreparedAction.openProfile => 'profile',
      JarvisPreparedAction.searchUser => 'user_search',
      JarvisPreparedAction.none => null,
    };
    if (target == null) return;
    contextManager.setPreviousAction(
      action: plan.action.name,
      target: target,
    );
  }

  /// Convenience — uses official [interact] entry.
  Future<String> reply(String text) async {
    final result = await interact(text);
    return result.message;
  }
}
