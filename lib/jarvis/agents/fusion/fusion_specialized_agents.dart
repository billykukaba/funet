/// Specialized Fusion capability agents (Flutter layer).
///
/// Intelligence contracts mirror jarvis-core `fusion_action.agents`.
/// FUNET executes session ops; these agents do not own UI widgets.
library;

import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_ops.dart';

enum FusionSpecializedAgentId {
  room,
  participant,
  stage,
  activity,
  media,
  communication,
  automation,
  safety,
  summary,
}

extension FusionSpecializedAgentIdCode on FusionSpecializedAgentId {
  String get code {
    switch (this) {
      case FusionSpecializedAgentId.room:
        return 'fusion_room';
      case FusionSpecializedAgentId.participant:
        return 'fusion_participant';
      case FusionSpecializedAgentId.stage:
        return 'fusion_stage';
      case FusionSpecializedAgentId.activity:
        return 'fusion_activity';
      case FusionSpecializedAgentId.media:
        return 'fusion_media';
      case FusionSpecializedAgentId.communication:
        return 'fusion_communication';
      case FusionSpecializedAgentId.automation:
        return 'fusion_automation';
      case FusionSpecializedAgentId.safety:
        return 'fusion_safety';
      case FusionSpecializedAgentId.summary:
        return 'fusion_summary';
    }
  }
}

FusionSpecializedAgentId agentForAction(String action) {
  switch (action) {
    case 'createRoom':
    case 'closeRoom':
    case 'joinRoom':
    case 'leaveBreakout':
      return FusionSpecializedAgentId.room;
    case 'moveParticipant':
    case 'muteParticipant':
    case 'removeParticipant':
      return FusionSpecializedAgentId.participant;
    case 'addToStage':
    case 'removeFromStage':
    case 'setMainSpeaker':
      return FusionSpecializedAgentId.stage;
    case 'createPoll':
    case 'startWatch':
    case 'startListen':
    case 'stopActivity':
      return FusionSpecializedAgentId.activity;
    case 'shareScreen':
    case 'stopSharing':
      return FusionSpecializedAgentId.media;
    case 'setCaptions':
    case 'setTranslation':
    case 'setLanguage':
      return FusionSpecializedAgentId.communication;
    case 'requestSummary':
      return FusionSpecializedAgentId.summary;
    default:
      return FusionSpecializedAgentId.room;
  }
}

/// Safety / permission checks before execution (mirrors Core FusionSafetyAgent).
class FusionSafetyAgent {
  FusionActionResult? denyIfNeeded(
    String action,
    FusionSessionContext? ctx,
  ) {
    if (ctx == null) return null;
    switch (action) {
      case 'createRoom':
      case 'closeRoom':
        if (!ctx.canManageRooms) {
          return FusionActionResult.fail(
            'Vous êtes ${ctx.localRole} et seul le Host / Co-host peut gérer les rooms.',
            permissionDenied: true,
            code: 'permission',
          );
        }
        return null;
      case 'moveParticipant':
      case 'muteParticipant':
        if (!ctx.canManageRooms && !ctx.canManageParticipants) {
          return FusionActionResult.fail(
            'Permission refusée pour gérer les participants '
            '(rôle : ${ctx.localRole}).',
            permissionDenied: true,
            code: 'permission',
          );
        }
        return null;
      case 'removeParticipant':
        if (!ctx.canRemoveFromFusion) {
          return FusionActionResult.fail(
            'Seul le Host peut retirer un participant.',
            permissionDenied: true,
            code: 'permission',
          );
        }
        return null;
      case 'addToStage':
      case 'removeFromStage':
      case 'setMainSpeaker':
        if (!ctx.canManageStage) {
          return FusionActionResult.fail(
            'Seul le Host / Co-host peut gérer le Stage.',
            permissionDenied: true,
            code: 'permission',
          );
        }
        return null;
      case 'createPoll':
      case 'startWatch':
      case 'startListen':
        if (!ctx.canCreateActivities) {
          return FusionActionResult.fail(
            'Seul le Host / Co-host peut lancer une activité.',
            permissionDenied: true,
            code: 'permission',
          );
        }
        return null;
      default:
        return null;
    }
  }
}

/// Executes a single plan step through [FusionSessionOps] (FUNET contract).
class FusionStepExecutor {
  FusionStepExecutor(this.ops);

  final FusionSessionOps ops;
  final FusionSafetyAgent safety = FusionSafetyAgent();

  FusionActionResult execute(
    FusionPlanStep step,
    FusionSessionContext? ctx,
  ) {
    final denied = safety.denyIfNeeded(step.action, ctx);
    if (denied != null) return denied;

    switch (step.action) {
      case 'createRoom':
        return ops.createBreakoutRoom(name: step.room ?? 'Breakout');
      case 'closeRoom':
        return ops.closeBreakoutRoom(step.room ?? '');
      case 'moveParticipant':
        final raw = step.participant;
        if (raw == null) {
          return FusionActionResult.fail('Participant manquant.', code: 'missing');
        }
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.moveParticipant(p, step.room ?? '');
      case 'removeParticipant':
        final raw = step.participant ?? '';
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.removeFromFusion(p);
      case 'muteParticipant':
        final raw = step.participant ?? '';
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.muteParticipant(p, muted: true);
      case 'addToStage':
        final raw = step.participant ?? '';
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.addToStage(p);
      case 'removeFromStage':
        final raw = step.participant ?? '';
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.removeFromStage(p);
      case 'setMainSpeaker':
        final raw = step.participant ?? '';
        final p = ctx?.participantMatch(raw) ?? raw;
        return ops.setPrimaryStage(p);
      case 'createPoll':
        return ops.startPoll(
          question: 'Sondage Fusion',
          options: const ['Oui', 'Non', 'Peut-être'],
        );
      case 'startWatch':
        return ops.startWatchTogether();
      case 'startListen':
        return ops.startListenTogether();
      case 'stopActivity':
        return ops.stopActivity();
      case 'shareScreen':
        return ops.shareScreen();
      case 'stopSharing':
        return ops.stopSharing();
      case 'setCaptions':
        return ops.setCaptionsEnabled(step.value != 'off');
      case 'setTranslation':
        return ops.setTranslationEnabled(step.value != 'off');
      case 'setLanguage':
        return ops.setPreferredLanguage(step.value ?? 'fr');
      case 'joinRoom':
        return ops.joinRoom(step.room ?? '');
      case 'leaveBreakout':
        return ops.leaveBreakoutToMain();
      case 'requestSummary':
        return FusionActionResult.ok(
          'Résumé préparé (ouvrir Summary UI).',
          code: 'requestSummary',
        );
      default:
        return FusionActionResult.fail('Action inconnue : ${step.action}');
    }
  }
}
