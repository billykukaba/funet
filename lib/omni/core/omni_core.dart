import 'package:funet/omni/action/action_gateway.dart';
import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/core/context_manager.dart';
import 'package:funet/omni/core/response_manager.dart';
import 'package:funet/omni/engine/action_engine.dart';
import 'package:funet/omni/engine/reasoning_engine.dart';
import 'package:funet/omni/identity/omni_identity.dart';
import 'package:funet/omni/intelligence/intelligence_layer.dart';
import 'package:funet/omni/intelligence/response_strategy.dart';
import 'package:funet/omni/knowledge/internal_knowledge.dart';
import 'package:funet/omni/knowledge/public_knowledge.dart';
import 'package:funet/omni/memory/memory_manager.dart';
import 'package:funet/omni/models/omni_models.dart';
import 'package:funet/omni/orchestrator/omni_orchestrator.dart';
import 'package:funet/omni/security/permission_manager.dart';
import 'package:funet/omni/unified/omni_capability.dart';
import 'package:funet/omni/unified/omni_unified_intelligence.dart';

/// Official result of [OmniCore.interact] — one intelligence, one voice.
class OmniInteractionResult {
  const OmniInteractionResult({
    required this.message,
    required this.core,
    this.unified,
    this.capabilitiesUsed = const [],
    this.requiresConfirmation = false,
    this.actionResult,
  });

  final String message;
  final OmniCoreResponse core;
  final OmniUnifiedReply? unified;
  final List<OmniCapability> capabilitiesUsed;
  final bool requiresConfirmation;
  final FunetActionResult? actionResult;

  bool get isPublicSafe => core.isPublicSafe;
  OmniActionPlan get actionPlan => core.actionPlan;
}

/// Unique entry point for all OMNI interactions in FUNET.
///
/// Hosts: Identity · Context · Core Reasoning · Unified Intelligence Core ·
/// Orchestrator · Action Gateway. Future suites plug in via the orchestrator —
/// they are **not** built in this foundation step.
class OmniCore {
  OmniCore({
    ContextManager? contextManager,
    ReasoningEngine? reasoningEngine,
    ActionEngine? actionEngine,
    MemoryManager? memoryManager,
    PublicKnowledge? publicKnowledge,
    InternalKnowledge? internalKnowledge,
    PermissionManager? permissionManager,
    ResponseManager? responseManager,
    OmniIdentity? identity,
    ActionGateway? actionGateway,
    OmniOrchestrator? orchestrator,
    OmniUnifiedIntelligence? unifiedIntelligence,
    FunetNavigationBridge? navigationBridge,
  })  : identity = identity ?? OmniIdentity.instance,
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
        OmniUnifiedIntelligence(intelligence: layer);

    this.orchestrator = orchestrator ??
        OmniOrchestrator(agentOrchestrator: layer.orchestrator);
  }

  late final ContextManager contextManager;
  final ReasoningEngine reasoningEngine;
  final ActionEngine actionEngine;
  final MemoryManager memoryManager;
  final PublicKnowledge publicKnowledge;
  final InternalKnowledge internalKnowledge;
  final PermissionManager permissionManager;
  late final ResponseManager responseManager;
  final OmniIdentity identity;
  late final ActionGateway actionGateway;
  late final OmniOrchestrator orchestrator;
  late final OmniUnifiedIntelligence unifiedIntelligence;

  /// Unified Intelligence Core (reasoning / plan / capability selection).
  IntelligenceLayer get unifiedIntelligenceCore => unifiedIntelligence.layer;

  /// Official unique entry — lightweight Core path, else Unified Intelligence.
  Future<OmniInteractionResult> interact(
    String text, {
    bool allowUserMemory = false,
    ResponseDetail detail = ResponseDetail.short,
    bool dispatchPreparedAction = false,
  }) async {
    final request = OmniRequest(text: text);
    final coreResult = await handle(request);

    if (coreResult.intent.kind != OmniIntentKind.unknown) {
      FunetActionResult? action;
      if (dispatchPreparedAction &&
          coreResult.actionPlan.action != OmniPreparedAction.none) {
        action = await actionGateway.dispatchPlan(coreResult.actionPlan);
      }
      return OmniInteractionResult(
        message: identity.speak(coreResult.message),
        core: coreResult,
        capabilitiesUsed: const [
          OmniCapability.safety,
          OmniCapability.navigation,
          OmniCapability.memory,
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
    return OmniInteractionResult(
      message: message,
      core: OmniCoreResponse(
        message: message,
        intent: OmniIntent(
          kind: OmniIntentKind.unknown,
          rawText: text,
          confidence: unified.intelligence.intention.confidence,
        ),
        actionPlan: const OmniActionPlan(action: OmniPreparedAction.none),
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
  Future<OmniCoreResponse> handle(OmniRequest request) async {
    final ctx = contextManager.forRequest(request);
    contextManager.update(ctx);
    final resolved = contextManager.observe(request.text);

    final analysisText = (resolved.expandedText?.trim().isNotEmpty ?? false)
        ? resolved.expandedText!.trim()
        : request.text;

    final intent = reasoningEngine.analyze(analysisText);

    if (intent.kind == OmniIntentKind.internalDenied ||
        !permissionManager.mayExposeToUser(intent.kind)) {
      return responseManager.build(
        message: permissionManager.internalDeniedMessage(internalKnowledge),
        intent: intent,
        isPublicSafe: false,
      );
    }

    if (intent.kind == OmniIntentKind.greeting) {
      memoryManager.tryPutTemporary('last_greeting', '1');
      return responseManager.build(
        message: identity.greeting(),
        intent: intent,
      );
    }

    if (intent.kind == OmniIntentKind.publicFaq) {
      final faq = publicKnowledge.answerFaq(intent.faqKey) ??
          publicKnowledge.aboutOmniShort();
      return responseManager.build(message: faq, intent: intent);
    }

    var plan = actionGateway.prepare(intent, analysisText);
    if (plan.action == OmniPreparedAction.none) {
      plan = _planFromResolvedGoal(resolved.resolvedGoal) ?? plan;
    }

    final closeTarget = _closeTargetFromGoal(resolved.resolvedGoal);
    if (closeTarget != null) {
      return responseManager.build(
        message:
            'Je prépare la fermeture de $closeTarget dans FUNET. '
            'L\'exécution complète sera branchée prochainement.',
        intent: OmniIntent(
          kind: OmniIntentKind.navigationPrep,
          rawText: analysisText,
          confidence: 0.75,
        ),
      );
    }

    if ((intent.kind == OmniIntentKind.navigationPrep ||
            plan.action != OmniPreparedAction.none) &&
        plan.action != OmniPreparedAction.none) {
      _rememberPreparedAction(plan);
      return responseManager.build(
        message:
            'Je prépare l\'ouverture demandée dans FUNET. '
            'L\'exécution complète sera branchée prochainement.',
        intent: intent.kind == OmniIntentKind.navigationPrep
            ? intent
            : OmniIntent(
                kind: OmniIntentKind.navigationPrep,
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

  OmniActionPlan? _planFromResolvedGoal(String? goal) {
    return switch (goal) {
      'open_chat' =>
        const OmniActionPlan(action: OmniPreparedAction.openChat),
      'open_profile' =>
        const OmniActionPlan(action: OmniPreparedAction.openProfile),
      _ => null,
    };
  }

  void _rememberPreparedAction(OmniActionPlan plan) {
    final target = switch (plan.action) {
      OmniPreparedAction.openHome => 'home',
      OmniPreparedAction.openChat => 'chat',
      OmniPreparedAction.openFlow => 'flow',
      OmniPreparedAction.openProfile => 'profile',
      OmniPreparedAction.searchUser => 'user_search',
      OmniPreparedAction.none => null,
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
