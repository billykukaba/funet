import 'package:jarvis_sdk/action/action_gateway.dart';
import 'package:jarvis_sdk/action/host_actions.dart';
import 'package:jarvis_sdk/core/context_manager.dart';
import 'package:jarvis_sdk/core/response_manager.dart';
import 'package:jarvis_sdk/engine/action_engine.dart';
import 'package:jarvis_sdk/engine/reasoning_engine.dart';
import 'package:jarvis_sdk/identity/jarvis_identity.dart';
import 'package:jarvis_sdk/intelligence/intelligence_layer.dart';
import 'package:jarvis_sdk/intelligence/intention_analyzer.dart';
import 'package:jarvis_sdk/intelligence/response_strategy.dart';
import 'package:jarvis_sdk/knowledge/internal_knowledge.dart';
import 'package:jarvis_sdk/knowledge/public_knowledge.dart';
import 'package:jarvis_sdk/memory/memory_manager.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';
import 'package:jarvis_sdk/orchestrator/jarvis_orchestrator.dart';
import 'package:jarvis_sdk/security/permission_manager.dart';
import 'package:jarvis_sdk/unified/jarvis_capability.dart';
import 'package:jarvis_sdk/unified/jarvis_unified_intelligence.dart';

/// Official result of [JarvisCore.interact] — one intelligence, one voice.
class JarvisInteractionResult {
  const JarvisInteractionResult({
    required this.message,
    required this.core,
    this.unified,
    this.capabilitiesUsed = const [],
    this.requiresConfirmation = false,
    this.actionResult,
    this.escalateToCloud = false,
  });

  final String message;
  final JarvisCoreResponse core;
  final JarvisUnifiedReply? unified;
  final List<JarvisCapability> capabilitiesUsed;
  final bool requiresConfirmation;
  final HostActionResult? actionResult;

  /// When true, product voice/chat should call the cloud Jarvis Core.
  final bool escalateToCloud;

  bool get isPublicSafe => core.isPublicSafe;
  JarvisActionPlan get actionPlan => core.actionPlan;
}

/// Unique entry point for all JARVIS interactions in a host application.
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
    HostNavigationBridge? navigationBridge,
  })  : identity = identity ?? JarvisIdentity.instance,
        memoryManager = memoryManager ?? MemoryManager(),
        reasoningEngine = reasoningEngine ?? ReasoningEngine(),
        actionEngine = actionEngine ?? ActionEngine(),
        internalKnowledge = internalKnowledge ?? InternalKnowledge(),
        permissionManager = permissionManager ?? const PermissionManager() {
    final memory = this.memoryManager;
    this.contextManager =
        contextManager ?? ContextManager(memoryManager: memory);
    this.contextManager.attachMemory(memory);

    this.publicKnowledge =
        publicKnowledge ?? PublicKnowledge(brand: this.identity.brand);

    this.responseManager =
        responseManager ?? ResponseManager(identity: this.identity);

    final bridge = navigationBridge ?? RecordingHostNavigationBridge();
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

    this.unifiedIntelligence =
        unifiedIntelligence ?? JarvisUnifiedIntelligence(intelligence: layer);

    this.orchestrator = orchestrator ??
        JarvisOrchestrator(agentOrchestrator: layer.orchestrator);
  }

  late final ContextManager contextManager;
  final ReasoningEngine reasoningEngine;
  final ActionEngine actionEngine;
  final MemoryManager memoryManager;
  late final PublicKnowledge publicKnowledge;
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
  ///
  /// When [preferLocalCapabilities] is true and Unified domain is unknown,
  /// [JarvisInteractionResult.escalateToCloud] is set so FUNET can call the
  /// server Jarvis Core without inventing a second local brain.
  Future<JarvisInteractionResult> interact(
    String text, {
    bool allowUserMemory = false,
    ResponseDetail detail = ResponseDetail.short,
    bool dispatchPreparedAction = false,
    bool preferLocalCapabilities = false,
  }) async {
    final request = JarvisRequest(text: text);
    final coreResult = await handle(
      request,
      dispatchPreparedAction: dispatchPreparedAction,
    );

    if (coreResult.intent.kind != JarvisIntentKind.unknown) {
      HostActionResult? action;
      if (dispatchPreparedAction &&
          coreResult.actionPlan.action != JarvisPreparedAction.none) {
        action = await actionGateway.dispatchPlan(coreResult.actionPlan);
      }
      final message = identity.speak(
        action != null && action.success && action.message.isNotEmpty
            ? action.message
            : coreResult.message,
      );
      return JarvisInteractionResult(
        message: message,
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

    final domain = unified.intelligence.intention.domain;
    final escalate = preferLocalCapabilities &&
        domain == IntentionDomain.unknown &&
        !unified.requiresConfirmation &&
        unified.actionResult == null;

    if (escalate) {
      return JarvisInteractionResult(
        message: identity.speak(unified.message),
        core: JarvisCoreResponse(
          message: unified.message,
          intent: JarvisIntent(
            kind: JarvisIntentKind.unknown,
            rawText: text,
            confidence: unified.intelligence.intention.confidence,
          ),
        ),
        unified: unified,
        capabilitiesUsed: unified.capabilitiesUsed,
        escalateToCloud: true,
      );
    }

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
  Future<JarvisCoreResponse> handle(
    JarvisRequest request, {
    bool dispatchPreparedAction = false,
  }) async {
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
      final product = identity.brand.productName;
      return responseManager.build(
        message: 'Je prépare la fermeture de $closeTarget dans $product. '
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
      final product = identity.brand.productName;
      final preparedMessage = dispatchPreparedAction
          ? 'J\'ouvre la page demandée dans $product.'
          : 'Je prépare l\'ouverture demandée dans $product.';
      return responseManager.build(
        message: preparedMessage,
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
