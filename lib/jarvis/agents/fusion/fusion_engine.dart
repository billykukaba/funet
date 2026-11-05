import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/fusion/event_manager.dart';
import 'package:funet/jarvis/agents/fusion/fusion_action_coordinator.dart';
import 'package:funet/jarvis/agents/fusion/fusion_analyzer.dart';
import 'package:funet/jarvis/agents/fusion/fusion_automation.dart';
import 'package:funet/jarvis/agents/fusion/fusion_core_client.dart';
import 'package:funet/jarvis/agents/fusion/fusion_intent_resolver.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_ops.dart';
import 'package:funet/jarvis/agents/fusion/participant_manager.dart';

export 'fusion_action_coordinator.dart';
export 'fusion_automation.dart';
export 'fusion_core_client.dart';
export 'fusion_intent_resolver.dart' show FusionIntent, FusionResolvedIntent;
export 'fusion_session_context.dart';
export 'fusion_session_ops.dart';
export 'fusion_specialized_agents.dart';

/// Optional hooks to FUNET Fusion UI — no-op by default (reversible).
abstract class FusionFunetBridge {
  void openFusionSetup({String? joinCode});
  void openFusionCall({String? title});
  void openFusionSummary({String? title});
}

/// Host for the live FUNET bridge (wired from UI). Agents use [_effectiveBridge].
abstract final class FusionBridgeHost {
  static FusionFunetBridge? live;
}

class NoopFusionFunetBridge implements FusionFunetBridge {
  @override
  void openFusionSetup({String? joinCode}) {}

  @override
  void openFusionCall({String? title}) {}

  @override
  void openFusionSummary({String? title}) {}
}

/// Fusion Engine — façade d'orchestration Fusion (Bible Tome 5 Q111–Q120).
///
/// Délègue aux agents spécialisés via [FusionActionCoordinator].
/// Pas de FusionSuperAgent, pas de second Orchestrator, pas de WebRTC.
/// Planification alignée JARVIS Core `fusion_action` ; exécution via FUNET ops.
class FusionEngine extends JarvisSpecializedAgent {
  FusionEngine({
    EventManager? eventManager,
    ParticipantManager? participantManager,
    FusionAnalyzer? analyzer,
    FusionFunetBridge? funetBridge,
    FusionSessionOps? sessionOps,
    FusionActionCoordinator? coordinator,
    FusionCoreClient? coreClient,
    bool preferCore = false,
    bool participantsPermissionDefault = true,
  })  : _events = eventManager ?? EventManager(),
        _participants = participantManager ?? ParticipantManager(),
        _analyzer = analyzer ?? FusionAnalyzer(),
        _bridge = funetBridge ?? NoopFusionFunetBridge(),
        _sessionOps = sessionOps,
        _coreClient = coreClient,
        _preferCore = preferCore,
        _participantsPermissionDefault = participantsPermissionDefault,
        _coordinator = coordinator ??
            FusionActionCoordinator(ops: sessionOps);

  final EventManager _events;
  final ParticipantManager _participants;
  final FusionAnalyzer _analyzer;
  final FusionFunetBridge _bridge;
  final FusionSessionOps? _sessionOps;
  final FusionActionCoordinator _coordinator;
  final FusionCoreClient? _coreClient;
  final bool _preferCore;
  final bool _participantsPermissionDefault;

  FusionFunetBridge get _effectiveBridge => FusionBridgeHost.live ?? _bridge;

  FusionSessionOps? get _ops => _sessionOps ?? FusionSessionOpsHost.live;

  EventManager get eventManager => _events;
  ParticipantManager get participantManager => _participants;
  FusionAnalyzer get analyzer => _analyzer;
  FusionActionCoordinator get coordinator => _coordinator;
  FusionAutomationStore get automations => _coordinator.automations;
  FusionCoreClient? get coreClient => _coreClient;

  static const String handlerEngine = 'fusion_engine';
  static const String handlerEvent = 'event_manager';
  static const String handlerParticipants = 'participant_manager';
  static const String handlerAnalyzer = 'fusion_analyzer';
  static const String handlerSession = 'fusion_session_ops';
  static const String handlerPlan = 'fusion_action_plan';
  static const String handlerAutomation = 'fusion_automation';
  static const String handlerCore = 'fusion_core_bridge';

  /// Optional remote orchestration (same Intent path as voice/text).
  /// Returns null when Core is unavailable — caller keeps local façade.
  Future<Map<String, dynamic>?> orchestrateViaCore(
    String text, {
    required String userId,
    FusionSessionContext? context,
    String surface = 'fusion',
    bool execute = false,
  }) async {
    final client = _coreClient;
    if (client == null) return null;
    return client.orchestrate(
      text: text,
      userId: userId,
      context: context,
      surface: surface,
      execute: execute,
      lastRoom: _coordinator.lastMovedRoom,
    );
  }

  @override
  JarvisAgentId get id => JarvisAgentId.fusion;

  /// API stable pour tests / router — délègue au résolveur Phase 7/8.
  FusionIntent resolveIntent(String utterance) {
    return FusionIntentResolver.resolve(
      utterance,
      hasPendingConfirmation: _coordinator.pendingPlan != null,
      lastRoom: _coordinator.lastMovedRoom,
    ).intent;
  }

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    if (_isDisallowedPrivate(request.text)) {
      return AgentResult.denied(
        'Fusion Engine n\'accède pas aux conversations privées hors session '
        'ni aux enregistrements non autorisés.',
      );
    }

    request.contextManager?.observe(request.text);

    final ctx = _resolveContext(request);
    _coordinator.attachOps(_ops);

    if (_preferCore && _coreClient != null) {
      final remote = await orchestrateViaCore(
        request.text,
        userId: ctx?.localUser ??
            request.contextManager?.conversation.extras['fusion_user'] ??
            'local',
        context: ctx,
        surface: ctx?.surface ?? 'fusion',
      );
      if (remote != null && remote['status'] != 'FAILED') {
        return AgentResult.selected(
          agentId: id,
          message: (remote['message'] as String?) ??
              'Plan Fusion reçu depuis JARVIS Core.',
          handler: handlerCore,
          prepared: remote['plan'] != null,
        );
      }
      // Core unreachable → continue with local façade (offline-safe).
    }

    final resolved = FusionIntentResolver.resolve(
      request.text,
      hasPendingConfirmation: _coordinator.pendingPlan != null,
      lastRoom: _coordinator.lastMovedRoom,
    );

    switch (resolved.intent) {
      case FusionIntent.confirmPending:
        return _fromCoordinator(_coordinator.confirmPending(confirm: true));
      case FusionIntent.cancelPending:
        return _fromCoordinator(_coordinator.confirmPending(confirm: false));
      case FusionIntent.createEvent:
        _effectiveBridge.openFusionSetup();
        final result = _events.prepareCreate();
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerEvent,
        );
      case FusionIntent.joinEvent:
        _effectiveBridge.openFusionSetup(joinCode: 'JOIN');
        return AgentResult.selected(
          agentId: id,
          message: 'Ouvre Fusion Setup pour rejoindre avec un code.',
          handler: handlerEvent,
        );
      case FusionIntent.leaveEvent:
        _effectiveBridge.openFusionSummary();
        final auto = _coordinator.runAutomationEvent('FusionEnded', ctx: ctx);
        return AgentResult.selected(
          agentId: id,
          message: auto.openedSummary
              ? '${auto.message} Préparation de la sortie / résumé de Fusion.'
              : 'Préparation de la sortie / résumé de Fusion.',
          handler: handlerAnalyzer,
        );
      case FusionIntent.summarize:
        _effectiveBridge.openFusionSummary();
        final result = _analyzer.summarize(
          title: ctx?.fusionTitle ??
              request.contextManager?.conversation.extras['fusion_title'],
        );
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerAnalyzer,
        );
      case FusionIntent.listParticipants:
        final permitted = _resolveParticipantPermission(request, ctx);
        final result = _participants.listParticipants(hasPermission: permitted);
        if (!result.allowed) {
          return AgentResult.denied(result.message);
        }
        if (ctx != null && ctx.participants.isNotEmpty) {
          return AgentResult.selected(
            agentId: id,
            message:
                'Participant Manager : ${ctx.participants.length} présent(s) '
                'dans « ${ctx.viewingRoomName} » — '
                '${ctx.participants.join(', ')}.',
            handler: handlerParticipants,
            prepared: false,
          );
        }
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerParticipants,
        );
      case FusionIntent.eventInfo:
        final info = _events.describeCycle(
          FusionEventInfo(
            title: ctx?.fusionTitle ?? 'Fusion en cours',
            phase: FusionEventPhase.live,
          ),
        );
        return AgentResult.selected(
          agentId: id,
          message: info.message,
          handler: handlerEvent,
        );
      case FusionIntent.ambiguous:
        return _clarify(resolved, ctx);
      case FusionIntent.followUpSame:
        return _handleFollowUp(resolved, ctx);
      case FusionIntent.scheduleAutomation:
        final rule = _coordinator.automations.createFromUtterance(
          request.text,
          roomId: ctx?.viewingRoomId,
        );
        if (rule == null) {
          return AgentResult.selected(
            agentId: id,
            message:
                'Je n\'ai pas pu créer cette automation. '
                'Ex. : « À la fin de cette Fusion, fais-moi le résumé. »',
            handler: handlerAutomation,
          );
        }
        return AgentResult.selected(
          agentId: id,
          message:
              'Automation créée : ${rule.trigger} → ${rule.action} '
              '(session_only=${rule.sessionOnly}).',
          handler: handlerAutomation,
          prepared: false,
        );
      case FusionIntent.moveParticipant:
      case FusionIntent.createRoom:
      case FusionIntent.closeRoom:
      case FusionIntent.removeParticipant:
        return _handlePlanned(resolved, ctx);
      case FusionIntent.addToStage:
        return _runOps(
          () => _ops!.addToStage(_matchParticipant(resolved.participant, ctx)!),
          ctx: ctx,
          need: () => ctx?.canManageStage == true,
          needMsg:
              'Vous n\'avez pas les permissions nécessaires pour gérer le Stage '
              '(Host / Co-host).',
        );
      case FusionIntent.removeFromStage:
        final who = resolved.participant ?? ctx?.stagePrimary;
        if (who == null) {
          return AgentResult.selected(
            agentId: id,
            message: 'Qui dois-je retirer du Stage ?',
            handler: handlerSession,
          );
        }
        return _runOps(
          () => _ops!.removeFromStage(_matchParticipant(who, ctx) ?? who),
          ctx: ctx,
          need: () => ctx?.canManageStage == true,
          needMsg:
              'Vous n\'avez pas les permissions nécessaires pour gérer le Stage.',
        );
      case FusionIntent.muteParticipant:
        return _runOps(
          () => _ops!.muteParticipant(
            _matchParticipant(resolved.participant, ctx)!,
            muted: true,
          ),
          ctx: ctx,
          need: () => ctx?.canManageParticipants == true,
          needMsg:
              'Vous n\'avez pas les permissions nécessaires pour couper un micro.',
        );
      case FusionIntent.startPoll:
        return _runOps(
          () => _ops!.startPoll(
            question: 'Sondage Fusion',
            options: const ['Oui', 'Non', 'Peut-être'],
          ),
          ctx: ctx,
          need: () => ctx?.canCreateActivities == true,
          needMsg: 'Seul le Host / Co-host peut lancer un sondage.',
        );
      case FusionIntent.startWatch:
        return _runOps(
          () => _ops!.startWatchTogether(),
          ctx: ctx,
          need: () => ctx?.canCreateActivities == true,
          needMsg: 'Seul le Host / Co-host peut lancer Watch Together.',
        );
      case FusionIntent.startListen:
        return _runOps(
          () => _ops!.startListenTogether(),
          ctx: ctx,
          need: () => ctx?.canCreateActivities == true,
          needMsg: 'Seul le Host / Co-host peut lancer Listen Together.',
        );
      case FusionIntent.stopActivity:
        return _runOps(() => _ops!.stopActivity(), ctx: ctx);
      case FusionIntent.shareScreen:
        return _runOps(() => _ops!.shareScreen(), ctx: ctx);
      case FusionIntent.stopSharing:
        return _runOps(() => _ops!.stopSharing(), ctx: ctx);
      case FusionIntent.enableCaptions:
        return _runOps(() => _ops!.setCaptionsEnabled(true), ctx: ctx);
      case FusionIntent.disableCaptions:
        return _runOps(() => _ops!.setCaptionsEnabled(false), ctx: ctx);
      case FusionIntent.enableTranslation:
        return _runOps(() => _ops!.setTranslationEnabled(true), ctx: ctx);
      case FusionIntent.setLanguage:
        return _runOps(
          () => _ops!.setPreferredLanguage(resolved.language ?? 'fr'),
          ctx: ctx,
        );
      case FusionIntent.joinRoom:
        if (resolved.room == null) {
          return AgentResult.selected(
            agentId: id,
            message: 'Quelle salle dois-je rejoindre ?',
            handler: handlerSession,
          );
        }
        return _runOps(() => _ops!.joinRoom(resolved.room!), ctx: ctx);
      case FusionIntent.leaveBreakout:
        return _runOps(() => _ops!.leaveBreakoutToMain(), ctx: ctx);
      case FusionIntent.genericFusion:
        return AgentResult.selected(
          agentId: id,
          message:
              'Fusion Engine prêt. '
              'Je peux gérer Stage, Breakout Rooms, activités, partage, '
              'captions / traduction, ou résumer la session — '
              'selon vos permissions.',
          handler: handlerEngine,
        );
    }
  }

  FusionSessionContext? _resolveContext(AgentRequest request) {
    final live = _ops?.currentContext();
    if (live != null) return live;
    final extras = request.contextManager?.conversation.extras;
    if (extras == null || extras.isEmpty) return null;
    final role = extras['fusion_role'] ??
        (extras['fusion_host'] == 'true' ? 'host' : 'participant');
    final partsRaw = extras['fusion_participants'] ?? '';
    final participants = partsRaw.isEmpty
        ? const <String>[]
        : partsRaw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return FusionSessionContext(
      fusionId: extras['fusion_id'],
      fusionTitle: extras['fusion_title'],
      localUser: extras['fusion_user'],
      localRole: role,
      viewingRoomId: extras['fusion_room_id'] ?? 'main',
      viewingRoomName: extras['fusion_room_name'] ?? 'Main Room',
      participants: participants,
      stagePrimary: extras['fusion_stage'],
      activeActivityType: extras['fusion_activity'],
      sharingActive: extras['fusion_sharing'] == 'true',
      captionsActive: extras['fusion_captions'] == 'true',
      translationActive: extras['fusion_translation'] == 'true',
      preferredLanguage: extras['fusion_lang'] ?? 'fr',
      jarvisEnabled: extras['fusion_jarvis'] != 'false',
      surface: extras['fusion_surface'] ?? 'fusion',
    );
  }

  bool _resolveParticipantPermission(
    AgentRequest request,
    FusionSessionContext? ctx,
  ) {
    if (ctx != null) return ctx.canManageParticipants || ctx.isHost;
    final flag = request.contextManager?.conversation.extras['fusion_host'];
    if (flag == 'false' || flag == '0') return false;
    if (flag == 'true' || flag == '1') return true;
    if (_isDisallowedPrivate(request.text)) return false;
    return _participantsPermissionDefault;
  }

  AgentResult _clarify(FusionResolvedIntent resolved, FusionSessionContext? ctx) {
    if (resolved.participant != null && resolved.room == null) {
      return AgentResult.selected(
        agentId: id,
        message:
            'Dans quelle salle dois-je déplacer ${resolved.participant} ?',
        handler: handlerSession,
      );
    }
    if (resolved.raw.contains('ajoute') || resolved.raw.contains('mets')) {
      return AgentResult.selected(
        agentId: id,
        message: 'Au Stage ou dans une Breakout Room ?',
        handler: handlerSession,
      );
    }
    return AgentResult.selected(
      agentId: id,
      message: 'Pouvez-vous préciser la cible de cette action Fusion ?',
      handler: handlerSession,
    );
  }

  Future<AgentResult> _handleFollowUp(
    FusionResolvedIntent resolved,
    FusionSessionContext? ctx,
  ) async {
    final room = resolved.room ?? _coordinator.lastMovedRoom;
    final who = resolved.participant;
    if (room == null || who == null) {
      return AgentResult.selected(
        agentId: id,
        message: 'Je n\'ai pas assez de contexte. Précisez la personne et la salle.',
        handler: handlerSession,
      );
    }
    return _handlePlanned(
      FusionResolvedIntent(
        intent: FusionIntent.moveParticipant,
        participant: who,
        participants: [who],
        room: room,
        raw: resolved.raw,
      ),
      ctx,
    );
  }

  Future<AgentResult> _handlePlanned(
    FusionResolvedIntent resolved,
    FusionSessionContext? ctx,
  ) async {
    final plan = FusionIntentResolver.buildPlan(resolved);
    if (plan == null) {
      return AgentResult.selected(
        agentId: id,
        message: 'Je n\'ai pas pu construire ce plan Fusion.',
        handler: handlerPlan,
      );
    }
    _coordinator.attachOps(_ops);
    return _fromCoordinator(_coordinator.executePlan(plan, ctx));
  }

  AgentResult _fromCoordinator(FusionCoordinatorResult result) {
    if (result.denied) {
      return AgentResult.denied(result.message);
    }
    if (result.openedSummary) {
      _effectiveBridge.openFusionSummary();
    }
    return AgentResult.selected(
      agentId: id,
      message: result.message,
      handler: result.state == FusionPlanExecutionState.waitingForConfirmation
          ? handlerPlan
          : handlerPlan,
      prepared: result.prepared,
    );
  }

  Future<AgentResult> _runOps(
    FusionActionResult Function() run, {
    FusionSessionContext? ctx,
    bool Function()? need,
    String? needMsg,
  }) async {
    if (_ops == null) {
      return AgentResult.selected(
        agentId: id,
        message:
            'Action Fusion préparée — ouvrez une session Call pour l\'exécuter.',
        handler: handlerSession,
        prepared: true,
      );
    }
    if (need != null && !need()) {
      return AgentResult.denied(
        needMsg ??
            'Vous n\'avez pas les permissions nécessaires pour cette action.',
      );
    }
    final result = run();
    if (result.permissionDenied) {
      return AgentResult.denied(result.message);
    }
    _coordinator.history.add(
      FusionActionHistoryEntry(
        at: DateTime.now(),
        action: 'session_op',
        agent: 'fusion_session_ops',
        success: result.success,
        message: result.message,
      ),
    );
    return AgentResult.selected(
      agentId: id,
      message: result.message,
      handler: handlerSession,
      prepared: false,
    );
  }

  String? _matchParticipant(String? name, FusionSessionContext? ctx) {
    if (name == null) return null;
    return ctx?.participantMatch(name) ?? name;
  }

  bool _isDisallowedPrivate(String text) {
    final n = text.toLowerCase();
    return n.contains('enregistrement secret') ||
        n.contains('messages privés') ||
        n.contains('message privé hors fusion') ||
        n.contains('espionner les participants') ||
        n.contains('données privées');
  }
}
