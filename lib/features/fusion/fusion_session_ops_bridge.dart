import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/domain/fusion_session_participant.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';
import 'package:funet/omni/agents/fusion/fusion_session_context.dart';
import 'package:funet/omni/agents/fusion/fusion_session_ops.dart';

/// Adaptateur FUNET → contrats OMNI [FusionSessionOps] (session Call active).
class FunetLiveFusionSessionOps implements FusionSessionOps {
  FunetLiveFusionSessionOps(this._session);

  FusionSessionController _session;

  void attach(FusionSessionController session) => _session = session;

  @override
  FusionSessionContext? currentContext() {
    final s = _session;
    final roles = <String, String>{
      for (final p in s.allParticipants) p.displayName: p.role.name,
    };
    return FusionSessionContext(
      fusionId: 'local-${s.localDisplayName}',
      fusionTitle: null,
      localUser: s.localDisplayName,
      localRole: s.localRole.name,
      viewingRoomId: s.viewingRoomId,
      viewingRoomName: s.viewingRoom.name,
      participants: s
          .participantsInRoom(s.viewingRoomId)
          .map((p) => p.displayName)
          .toList(),
      participantRoles: roles,
      rooms: [
        for (final r in s.openRooms)
          FusionRoomSnapshot(
            id: r.id,
            name: r.name,
            isMain: r.isMain,
            participantCount: s.countInRoom(r.id),
          ),
      ],
      stagePrimary: s.primaryStageName(s.viewingRoomId),
      stageParticipants: s.stageNamesIn(s.viewingRoomId),
      activeActivityType: s.viewingActivity?.type.name,
      sharingActive: s.viewingSharedContent != null,
      captionsActive: s.captionsActive,
      translationActive: s.translationActive,
      preferredLanguage: s.preferredLanguageCode,
      omniEnabled: s.omniEnabledForSession,
      surface: 'fusion',
    );
  }

  @override
  FusionActionResult createBreakoutRoom({required String name, int? capacity}) {
    if (!_session.canManageRooms) {
      return FusionActionResult.fail(
        'Permission refusée : seul Host / Co-host peut créer une room.',
        permissionDenied: true,
        code: 'permission',
      );
    }
    final room = _session.createBreakoutRoom(name: name, capacity: capacity);
    if (room == null) {
      return FusionActionResult.fail('Impossible de créer la room « $name ».');
    }
    return FusionActionResult.ok(
      'Breakout Room « ${room.name} » créée.',
      code: 'createRoom',
      details: {'roomId': room.id, 'name': room.name},
    );
  }

  @override
  FusionActionResult closeBreakoutRoom(String roomIdOrName) {
    if (!_session.canManageRooms) {
      return FusionActionResult.fail(
        'Permission refusée pour fermer une room.',
        permissionDenied: true,
      );
    }
    final room = _resolveRoom(roomIdOrName);
    if (room == null || room.isMain) {
      return FusionActionResult.fail('Room « $roomIdOrName » introuvable.');
    }
    final ok = _session.closeBreakoutRoom(room.id);
    return ok
        ? FusionActionResult.ok(
            'Room « ${room.name} » fermée — participants ramenés en Main Room.',
            code: 'closeRoom',
          )
        : FusionActionResult.fail('Échec fermeture de « ${room.name} ».');
  }

  @override
  FusionActionResult moveParticipant(String participant, String roomIdOrName) {
    if (!_session.canManageRooms && !_session.canManageParticipants) {
      return FusionActionResult.fail(
        'Permission refusée pour déplacer un participant.',
        permissionDenied: true,
      );
    }
    final p = _session.participantByName(participant);
    FusionSessionParticipant? fuzzy;
    if (p == null) {
      for (final e in _session.allParticipants) {
        if (e.displayName.toLowerCase().contains(participant.toLowerCase())) {
          fuzzy = e;
          break;
        }
      }
    }
    final target = p ?? fuzzy;
    if (target == null) {
      return FusionActionResult.fail('Participant « $participant » introuvable.');
    }
    final room = _resolveRoom(roomIdOrName);
    if (room == null) {
      return FusionActionResult.fail('Salle « $roomIdOrName » introuvable.');
    }
    final from = _session.roomNameFor(target.displayName);
    final ok = _session.moveParticipant(target.displayName, room.id);
    return ok
        ? FusionActionResult.ok(
            '${target.displayName} a été déplacé(e) de $from vers ${room.name}.',
            code: 'moveParticipant',
            details: {
              'participant': target.displayName,
              'from': from,
              'to': room.name,
            },
          )
        : FusionActionResult.fail(
            'Impossible de déplacer ${target.displayName} vers ${room.name}.',
          );
  }

  @override
  FusionActionResult addToStage(String participant) {
    if (!_session.canManageStage) {
      return FusionActionResult.fail(
        'Permission refusée pour le Stage.',
        permissionDenied: true,
      );
    }
    final ok = _session.addToStage(participant);
    return ok
        ? FusionActionResult.ok('$participant ajouté(e) au Stage.')
        : FusionActionResult.fail('Impossible d\'ajouter $participant au Stage.');
  }

  @override
  FusionActionResult removeFromStage(String participant) {
    if (!_session.canManageStage) {
      return FusionActionResult.fail(
        'Permission refusée pour le Stage.',
        permissionDenied: true,
      );
    }
    final ok = _session.removeFromStage(participant);
    return ok
        ? FusionActionResult.ok('$participant retiré(e) du Stage.')
        : FusionActionResult.fail('Impossible de retirer $participant du Stage.');
  }

  @override
  FusionActionResult setPrimaryStage(String participant) {
    final ok = _session.setPrimaryStage(participant);
    return ok
        ? FusionActionResult.ok('$participant est maintenant le participant principal.')
        : FusionActionResult.fail('Impossible de définir le participant principal.');
  }

  @override
  FusionActionResult muteParticipant(String participant, {required bool muted}) {
    if (!_session.canMuteOthers) {
      return FusionActionResult.fail(
        'Permission refusée pour mute.',
        permissionDenied: true,
      );
    }
    final ok = _session.setMicMuted(participant, muted);
    return ok
        ? FusionActionResult.ok(
            muted
                ? 'Micro de $participant coupé (simulé).'
                : 'Micro de $participant réactivé (simulé).',
          )
        : FusionActionResult.fail('Impossible de modifier le micro.');
  }

  @override
  FusionActionResult removeFromFusion(String participant) {
    if (!_session.canRemoveFromFusion) {
      return FusionActionResult.fail(
        'Seul le Host peut retirer un participant.',
        permissionDenied: true,
      );
    }
    final ok = _session.removeFromFusion(participant);
    return ok
        ? FusionActionResult.ok('$participant a été retiré(e) de la Fusion.')
        : FusionActionResult.fail('Impossible de retirer $participant.');
  }

  @override
  FusionActionResult startWatchTogether({String? title}) {
    final a = _session.createWatchTogether(title: title ?? 'Film Fusion');
    return a == null
        ? FusionActionResult.fail(
            'Permission refusée ou échec Watch Together.',
            permissionDenied: !_session.canCreateActivities,
          )
        : FusionActionResult.ok('Watch Together démarré — ${a.displayTitle}.');
  }

  @override
  FusionActionResult startListenTogether({String? title}) {
    final a = _session.createListenTogether(title: title ?? 'Playlist Fusion');
    return a == null
        ? FusionActionResult.fail(
            'Permission refusée ou échec Listen Together.',
            permissionDenied: !_session.canCreateActivities,
          )
        : FusionActionResult.ok('Listen Together démarré — ${a.displayTitle}.');
  }

  @override
  FusionActionResult startPoll({
    required String question,
    required List<String> options,
  }) {
    final a = _session.createPoll(question: question, options: options);
    return a == null
        ? FusionActionResult.fail(
            'Permission refusée ou sondage invalide.',
            permissionDenied: !_session.canCreateActivities,
          )
        : FusionActionResult.ok('Sondage lancé — $question.');
  }

  @override
  FusionActionResult stopActivity() {
    final ok = _session.stopActivity();
    return ok
        ? FusionActionResult.ok('Activité arrêtée.')
        : FusionActionResult.fail('Aucune activité à arrêter.');
  }

  @override
  FusionActionResult shareScreen() {
    final ok = _session.shareContent(
      type: FusionStageContentType.screen,
      title: 'Écran partagé',
      subtitle: 'Via OMNI (simulé)',
    );
    return ok
        ? FusionActionResult.ok('Partage d\'écran démarré (simulé).')
        : FusionActionResult.fail('Impossible de partager l\'écran.');
  }

  @override
  FusionActionResult stopSharing() {
    final ok = _session.stopSharing();
    return ok
        ? FusionActionResult.ok('Partage arrêté.')
        : FusionActionResult.fail('Aucun partage actif.');
  }

  @override
  FusionActionResult setCaptionsEnabled(bool enabled) {
    _session.setCaptionsEnabled(enabled);
    return FusionActionResult.ok(
      enabled ? 'Sous-titres activés.' : 'Sous-titres désactivés.',
    );
  }

  @override
  FusionActionResult setTranslationEnabled(bool enabled) {
    _session.setTranslationEnabled(enabled);
    return FusionActionResult.ok(
      enabled ? 'Traduction activée.' : 'Traduction désactivée.',
    );
  }

  @override
  FusionActionResult setPreferredLanguage(String code) {
    _session.setPreferredLanguage(code);
    return FusionActionResult.ok('Langue de compréhension : $code.');
  }

  @override
  FusionActionResult joinRoom(String roomIdOrName) {
    final room = _resolveRoom(roomIdOrName);
    if (room == null) {
      return FusionActionResult.fail('Salle « $roomIdOrName » introuvable.');
    }
    final ok = _session.joinRoom(room.id);
    return ok
        ? FusionActionResult.ok('Vous avez rejoint « ${room.name} ».')
        : FusionActionResult.fail('Impossible de rejoindre « ${room.name} ».');
  }

  @override
  FusionActionResult leaveBreakoutToMain() {
    final ok = _session.leaveBreakoutToMain();
    return ok
        ? FusionActionResult.ok('Retour à la Main Room.')
        : FusionActionResult.fail('Impossible de revenir en Main Room.');
  }

  FusionRoom? _resolveRoom(String idOrName) {
    final direct = _session.roomById(idOrName);
    if (direct != null) return direct;
    final n = idOrName.trim().toLowerCase();
    if (n == 'main' || n == 'main room') {
      return _session.mainRoom;
    }
    for (final r in _session.openRooms) {
      if (r.name.toLowerCase() == n) return r;
      if (r.name.toLowerCase().contains(n)) return r;
    }
    return null;
  }
}
