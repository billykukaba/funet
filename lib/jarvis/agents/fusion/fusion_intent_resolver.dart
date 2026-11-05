import 'package:funet/jarvis/agents/fusion/fusion_session_ops.dart';

/// Intentions Fusion (sous-routing dans FusionEngine — pas un IntentEngine parallèle).
enum FusionIntent {
  createEvent,
  joinEvent,
  leaveEvent,
  summarize,
  listParticipants,
  eventInfo,
  moveParticipant,
  addToStage,
  removeFromStage,
  createRoom,
  closeRoom,
  joinRoom,
  leaveBreakout,
  muteParticipant,
  removeParticipant,
  startWatch,
  startListen,
  startPoll,
  stopActivity,
  shareScreen,
  stopSharing,
  enableCaptions,
  disableCaptions,
  enableTranslation,
  setLanguage,
  confirmPending,
  cancelPending,
  followUpSame,
  scheduleAutomation,
  ambiguous,
  genericFusion,
}

class FusionResolvedIntent {
  const FusionResolvedIntent({
    required this.intent,
    this.participant,
    this.participants = const [],
    this.room,
    this.language,
    this.roomCount,
    this.raw = '',
  });

  final FusionIntent intent;
  final String? participant;
  final List<String> participants;
  final String? room;
  final String? language;
  final int? roomCount;
  final String raw;
}

/// Résolveur d'intentions Fusion (NL souple, pas une liste figée exhaustive).
abstract final class FusionIntentResolver {
  static FusionResolvedIntent resolve(
    String utterance, {
    bool hasPendingConfirmation = false,
    String? lastRoom,
  }) {
    final n = _normalize(utterance);

    if (hasPendingConfirmation) {
      if (_isAffirm(n)) {
        return FusionResolvedIntent(intent: FusionIntent.confirmPending, raw: n);
      }
      if (_isCancel(n)) {
        return FusionResolvedIntent(intent: FusionIntent.cancelPending, raw: n);
      }
    }

    if (_isCancel(n)) {
      return FusionResolvedIntent(intent: FusionIntent.cancelPending, raw: n);
    }

    if (_isFollowUpSame(n) && lastRoom != null) {
      final who = _extractNames(n);
      return FusionResolvedIntent(
        intent: FusionIntent.followUpSame,
        participant: who.isEmpty ? null : who.first,
        participants: who,
        room: lastRoom,
        raw: n,
      );
    }

    if (_isCreate(n)) {
      return FusionResolvedIntent(intent: FusionIntent.createEvent, raw: n);
    }
    if (_isJoinFusion(n)) {
      return FusionResolvedIntent(intent: FusionIntent.joinEvent, raw: n);
    }
    if (_isLeaveFusion(n)) {
      return FusionResolvedIntent(intent: FusionIntent.leaveEvent, raw: n);
    }
    if (_isSummarize(n)) {
      return FusionResolvedIntent(intent: FusionIntent.summarize, raw: n);
    }
    if (_isEventInfo(n)) {
      return FusionResolvedIntent(intent: FusionIntent.eventInfo, raw: n);
    }
    if (_isListParticipants(n)) {
      return const FusionResolvedIntent(intent: FusionIntent.listParticipants);
    }

    if (_isEnableCaptions(n)) {
      return FusionResolvedIntent(intent: FusionIntent.enableCaptions, raw: n);
    }
    if (_isDisableCaptions(n)) {
      return FusionResolvedIntent(intent: FusionIntent.disableCaptions, raw: n);
    }
    if (_isEnableTranslation(n)) {
      return FusionResolvedIntent(intent: FusionIntent.enableTranslation, raw: n);
    }
    final lang = _extractLanguage(n);
    if (lang != null &&
        (n.contains('traduction') ||
            n.contains('traduis') ||
            n.contains('langue') ||
            n.contains('remets'))) {
      return FusionResolvedIntent(
        intent: FusionIntent.setLanguage,
        language: lang,
        raw: n,
      );
    }

    if (_isStopSharing(n)) {
      return FusionResolvedIntent(intent: FusionIntent.stopSharing, raw: n);
    }
    if (_isShareScreen(n)) {
      return FusionResolvedIntent(intent: FusionIntent.shareScreen, raw: n);
    }

    if (_isStopActivity(n)) {
      return FusionResolvedIntent(intent: FusionIntent.stopActivity, raw: n);
    }
    if (_isStartPoll(n)) {
      return FusionResolvedIntent(intent: FusionIntent.startPoll, raw: n);
    }
    if (_isStartWatch(n)) {
      return FusionResolvedIntent(intent: FusionIntent.startWatch, raw: n);
    }
    if (_isStartListen(n)) {
      return FusionResolvedIntent(intent: FusionIntent.startListen, raw: n);
    }

    if (_isCreateAndMove(n)) {
      final room = _extractRoomName(n) ?? 'Design';
      final names = _extractNames(n);
      return FusionResolvedIntent(
        intent: FusionIntent.createRoom,
        room: room,
        participants: names,
        roomCount: 1,
        raw: n,
      );
    }

    if (_isCreateRooms(n)) {
      final count = _extractRoomCount(n) ?? 1;
      final name = _extractRoomName(n) ?? 'Breakout';
      return FusionResolvedIntent(
        intent: FusionIntent.createRoom,
        room: name,
        roomCount: count,
        raw: n,
      );
    }
    if (_isCloseRoom(n)) {
      return FusionResolvedIntent(
        intent: FusionIntent.closeRoom,
        room: _extractRoomName(n),
        raw: n,
      );
    }
    if (_isLeaveBreakout(n)) {
      return FusionResolvedIntent(intent: FusionIntent.leaveBreakout, raw: n);
    }
    if (_isJoinRoom(n)) {
      return FusionResolvedIntent(
        intent: FusionIntent.joinRoom,
        room: _extractRoomName(n),
        raw: n,
      );
    }

    if (_isAddToStage(n)) {
      final names = _extractNames(n);
      return FusionResolvedIntent(
        intent: names.isEmpty ? FusionIntent.ambiguous : FusionIntent.addToStage,
        participant: names.isEmpty ? null : names.first,
        participants: names,
        raw: n,
      );
    }
    if (_isRemoveFromStage(n)) {
      final names = _extractNames(n);
      return FusionResolvedIntent(
        intent: FusionIntent.removeFromStage,
        participant: names.isEmpty ? null : names.first,
        participants: names,
        raw: n,
      );
    }

    if (_isMute(n)) {
      final names = _extractNames(n);
      return FusionResolvedIntent(
        intent: names.isEmpty ? FusionIntent.ambiguous : FusionIntent.muteParticipant,
        participant: names.isEmpty ? null : names.first,
        raw: n,
      );
    }
    if (_isRemoveParticipant(n)) {
      final names = _extractNames(n);
      return FusionResolvedIntent(
        intent: names.isEmpty
            ? FusionIntent.ambiguous
            : FusionIntent.removeParticipant,
        participant: names.isEmpty ? null : names.first,
        raw: n,
      );
    }

    if (_isMove(n)) {
      final names = _extractNames(n);
      final room = _extractRoomAfterDans(n) ?? _extractRoomName(n);
      if (names.isEmpty) {
        return FusionResolvedIntent(
          intent: FusionIntent.ambiguous,
          room: room,
          raw: n,
        );
      }
      if (room == null || room.isEmpty) {
        return FusionResolvedIntent(
          intent: FusionIntent.ambiguous,
          participant: names.first,
          participants: names,
          raw: n,
        );
      }
      return FusionResolvedIntent(
        intent: FusionIntent.moveParticipant,
        participant: names.first,
        participants: names,
        room: room,
        raw: n,
      );
    }

    // Multi already handled above before createRooms.

    if (_isScheduleAutomation(n)) {
      return FusionResolvedIntent(
        intent: FusionIntent.scheduleAutomation,
        raw: n,
      );
    }

    return FusionResolvedIntent(intent: FusionIntent.genericFusion, raw: n);
  }

  static FusionActionPlan? buildPlan(FusionResolvedIntent resolved) {
    switch (resolved.intent) {
      case FusionIntent.createRoom:
        final count = resolved.roomCount ?? 1;
        final base = resolved.room?.trim().isNotEmpty == true
            ? resolved.room!.trim()
            : 'Breakout';
        final steps = <FusionPlanStep>[];
        final parallel = count > 1 ? 'rooms' : null;
        for (var i = 0; i < count; i++) {
          final name = count == 1 ? base : '$base ${i + 1}';
          steps.add(
            FusionPlanStep(
              action: 'createRoom',
              label: 'Créer $name',
              room: name,
              stepId: 'c$i',
              parallelGroup: parallel,
              agentCode: 'fusion_room',
            ),
          );
        }
        for (var i = 0; i < resolved.participants.length; i++) {
          final p = resolved.participants[i];
          if (p.toLowerCase() == base.toLowerCase()) continue;
          steps.add(
            FusionPlanStep(
              action: 'moveParticipant',
              label: 'Déplacer $p → $base',
              participant: p,
              room: base,
              stepId: 'm$i',
              dependsOn: const ['c0'],
              agentCode: 'fusion_participant',
            ),
          );
        }
        final sensitive = resolved.participants.isNotEmpty;
        return FusionActionPlan(
          id: 'plan_room_${DateTime.now().millisecondsSinceEpoch}',
          steps: steps,
          requireConfirmation: sensitive && steps.length > 2,
          confirmationPrompt: sensitive
              ? 'Créer « $base » et y déplacer ${resolved.participants.join(', ')} ?'
              : null,
        );
      case FusionIntent.moveParticipant:
        final room = resolved.room!;
        final people = resolved.participants.isNotEmpty
            ? resolved.participants
            : [resolved.participant!];
        return FusionActionPlan(
          id: 'plan_move_${DateTime.now().millisecondsSinceEpoch}',
          steps: [
            for (var i = 0; i < people.length; i++)
              FusionPlanStep(
                action: 'moveParticipant',
                label: 'Déplacer ${people[i]} → $room',
                participant: people[i],
                room: room,
                stepId: 'm$i',
                agentCode: 'fusion_participant',
              ),
          ],
        );
      case FusionIntent.closeRoom:
        return FusionActionPlan(
          id: 'plan_close_${DateTime.now().millisecondsSinceEpoch}',
          steps: [
            FusionPlanStep(
              action: 'closeRoom',
              label: 'Fermer ${resolved.room ?? 'la room'}',
              room: resolved.room,
              stepId: 'x0',
              agentCode: 'fusion_room',
            ),
          ],
          requireConfirmation: true,
          confirmationPrompt:
              'Fermer la Breakout Room « ${resolved.room ?? '?'} » ? '
              'Les participants seront ramenés en Main Room.',
        );
      case FusionIntent.removeParticipant:
        return FusionActionPlan(
          id: 'plan_remove_${DateTime.now().millisecondsSinceEpoch}',
          steps: [
            FusionPlanStep(
              action: 'removeParticipant',
              label: 'Retirer ${resolved.participant}',
              participant: resolved.participant,
              stepId: 'r0',
              agentCode: 'fusion_participant',
            ),
          ],
          requireConfirmation: true,
          confirmationPrompt:
              'Retirer ${resolved.participant} de la Fusion ?',
        );
      default:
        return null;
    }
  }

  static String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool _isAffirm(String n) =>
      n == 'oui' ||
      n == 'ok' ||
      n == 'confirme' ||
      n == 'confirmer' ||
      n.contains('oui confirme') ||
      n.contains('vas y') ||
      n.contains('fais le');

  static bool _isCancel(String n) =>
      n == 'annule' ||
      n == 'annuler' ||
      n.contains('annule') ||
      n.contains('laisse tomber') ||
      n.contains('stop');

  static bool _isFollowUpSame(String n) =>
      n.contains('aussi') ||
      n.contains('pareil') ||
      n.contains('également') ||
      n.contains('egalement') ||
      n.contains('lui aussi') ||
      n.contains('elle aussi');

  static bool _isCreate(String n) =>
      n.contains('crée une fusion') ||
      n.contains('cree une fusion') ||
      n.contains('créer une fusion') ||
      n.contains('creer une fusion') ||
      n.contains('lance une fusion') ||
      n.contains('démarre une fusion') ||
      n.contains('demarre une fusion') ||
      n.contains('ouvre une fusion');

  static bool _isJoinFusion(String n) =>
      n.contains('rejoins la fusion') ||
      n.contains('rejoindre la fusion') ||
      n.contains('rejoindre une fusion');

  static bool _isLeaveFusion(String n) =>
      n.contains('quitte la fusion') ||
      n.contains('quitter la fusion') ||
      n.contains('termine la fusion') ||
      n.contains('terminer la fusion');

  static bool _isSummarize(String n) =>
      n.contains('résume') ||
      n.contains('resume') ||
      n.contains('résumer') ||
      n.contains('qu est ce qu on a décidé') ||
      n.contains('quelles décisions') ||
      n.contains('quelles sont les tâches') ||
      n.contains('quelles sont les taches');

  static bool _isEventInfo(String n) =>
      n.contains('état de la fusion') ||
      n.contains('etat de la fusion') ||
      n.contains('info fusion') ||
      n.contains('cycle de la fusion');

  static bool _isListParticipants(String n) =>
      n.contains('montre les participants') ||
      n.contains('liste des participants') ||
      n.contains('qui est dans la fusion') ||
      n.contains('participants de la fusion') ||
      (n.contains('participants') &&
          (n.contains('montre') || n.contains('liste') || n.contains('qui')));

  static bool _isEnableCaptions(String n) =>
      (n.contains('sous titres') ||
          n.contains('sous-titres') ||
          n.contains('captions')) &&
      (n.contains('active') ||
          n.contains('activer') ||
          n.contains('mets') ||
          n.contains('affiche'));

  static bool _isDisableCaptions(String n) =>
      (n.contains('sous titres') || n.contains('captions')) &&
      (n.contains('désactive') ||
          n.contains('desactive') ||
          n.contains('arrête') ||
          n.contains('arrete'));

  static bool _isEnableTranslation(String n) =>
      n.contains('active la traduction') ||
      n.contains('activer la traduction') ||
      n.contains('traduction en direct');

  static bool _isShareScreen(String n) =>
      n.contains('partage mon écran') ||
      n.contains('partage mon ecran') ||
      n.contains('partager mon écran') ||
      n.contains('partager mon ecran') ||
      n.contains('partage écran') ||
      n.contains('partage ecran');

  static bool _isStopSharing(String n) =>
      n.contains('arrête le partage') ||
      n.contains('arrete le partage') ||
      n.contains('stoppe le partage') ||
      n.contains('arrêter le partage');

  static bool _isStartPoll(String n) =>
      n.contains('lance un sondage') ||
      n.contains('lancer un sondage') ||
      n.contains('crée un sondage') ||
      n.contains('cree un sondage');

  static bool _isStartWatch(String n) =>
      n.contains('watch together') ||
      n.contains('lance watch') ||
      n.contains('regarder ensemble');

  static bool _isStartListen(String n) =>
      n.contains('listen together') ||
      n.contains('écoute ensemble') ||
      n.contains('ecoute ensemble');

  static bool _isStopActivity(String n) =>
      n.contains('arrête l activité') ||
      n.contains('arrete l activite') ||
      n.contains('arrête ça') ||
      n.contains('arrete ca') ||
      n.contains('stoppe l activité');

  static bool _isCreateRooms(String n) =>
      n.contains('crée une salle') ||
      n.contains('cree une salle') ||
      n.contains('crée des salles') ||
      n.contains('crée deux salles') ||
      n.contains('cree deux salles') ||
      n.contains('créer une breakout') ||
      n.contains('crée une breakout') ||
      n.contains('crée breakout');

  static bool _isCreateAndMove(String n) =>
      (n.contains('crée') || n.contains('cree')) &&
      (n.contains('mets') || n.contains('met') || n.contains('déplace')) &&
      (n.contains('salle') || n.contains('dedans') || n.contains('dans'));

  static bool _isScheduleAutomation(String n) =>
      n.contains('quand ') ||
      n.contains('à la fin') ||
      n.contains('a la fin') ||
      n.contains('automatis');

  static bool _isCloseRoom(String n) =>
      n.contains('ferme la salle') ||
      n.contains('fermer la salle') ||
      n.contains('ferme la breakout') ||
      n.contains('ferme la room');

  static bool _isJoinRoom(String n) =>
      n.contains('rejoins') &&
      (n.contains('salle') || n.contains('room') || n.contains('breakout'));

  static bool _isLeaveBreakout(String n) =>
      n.contains('retour main') ||
      n.contains('retour à la fusion') ||
      n.contains('quitte la breakout') ||
      n.contains('reviens en main');

  static bool _isAddToStage(String n) =>
      n.contains('au stage') ||
      n.contains('sur le stage') ||
      (n.contains('ajoute') && n.contains('stage')) ||
      (n.contains('mets') && n.contains('stage'));

  static bool _isRemoveFromStage(String n) =>
      (n.contains('retire') && n.contains('stage')) ||
      (n.contains('enlève') && n.contains('stage')) ||
      (n.contains('enleve') && n.contains('stage')) ||
      n.contains('du stage');

  static bool _isMove(String n) =>
      n.contains('déplace') ||
      n.contains('deplace') ||
      (n.contains('envoie') && (n.contains('salle') || n.contains('dans')));

  static bool _isMute(String n) =>
      n.contains('coupe le micro') ||
      n.contains('mute') ||
      (n.contains('micro') && n.contains('coupe'));

  static bool _isRemoveParticipant(String n) =>
      n.contains('retire de la fusion') ||
      n.contains('exclut') ||
      n.contains('expulse');

  static int? _extractRoomCount(String n) {
    if (n.contains('deux')) return 2;
    if (n.contains('trois')) return 3;
    final m = RegExp(r'(\d+)\s+salles?').firstMatch(n);
    if (m != null) return int.tryParse(m.group(1)!);
    return null;
  }

  static String? _extractRoomAfterDans(String n) {
    final m = RegExp(r'dans\s+(?:la\s+salle\s+)?([a-z0-9_\-]+)').firstMatch(n);
    return m?.group(1);
  }

  static String? _extractRoomName(String n) {
    for (final known in [
      'design',
      'marketing',
      'discussion',
      'main',
      'breakout',
    ]) {
      if (n.contains(known)) return known[0].toUpperCase() + known.substring(1);
    }
    final m = RegExp(r'salle\s+([a-z0-9_\-]+)').firstMatch(n);
    if (m != null) {
      final s = m.group(1)!;
      return s[0].toUpperCase() + s.substring(1);
    }
    return _extractRoomAfterDans(n);
  }

  static String? _extractLanguage(String n) {
    if (n.contains('anglais') || n.contains('english')) return 'en-US';
    if (n.contains('français') || n.contains('francais') || n.contains('french')) {
      return 'fr';
    }
    if (n.contains('espagnol') || n.contains('español') || n.contains('spanish')) {
      return 'es';
    }
    if (n.contains('swahili') || n.contains('kiswahili')) return 'sw';
    return null;
  }

  static List<String> _extractNames(String n) {
    // Heuristique légère : tokens capitalisés dans l'original via raw non normalisé
    // — on travaille sur normalisé : chercher motifs connus.
    final stop = {
      'déplace',
      'deplace',
      'ajoute',
      'mets',
      'met',
      'retire',
      'enlève',
      'enleve',
      'dans',
      'la',
      'le',
      'les',
      'au',
      'du',
      'sur',
      'stage',
      'salle',
      'room',
      'breakout',
      'fusion',
      'et',
      'aussi',
      'micro',
      'mute',
      'vers',
      'une',
      'un',
      'des',
      'crée',
      'cree',
      'créer',
      'dedans',
      'jarvis',
      'moi',
      'lui',
      'elle',
      'pareil',
      'design',
      'marketing',
      'product',
    };
    final parts = n.split(' ');
    final names = <String>[];
    for (final p in parts) {
      if (p.length < 2) continue;
      if (stop.contains(p)) continue;
      if (RegExp(r'^\d+$').hasMatch(p)) continue;
      // Garder tokens plausibles (prénoms mock courants / libres)
      if (p == 'alex' ||
          p == 'sarah' ||
          p == 'sam' ||
          p == 'mia' ||
          p == 'host' ||
          p.length >= 3) {
        final pretty = p[0].toUpperCase() + p.substring(1);
        if (!names.contains(pretty) && !stop.contains(p)) {
          // Filtrer verbes restants
          if ({
            'active',
            'activer',
            'partage',
            'partager',
            'lance',
            'lancer',
            'montre',
            'liste',
            'ferme',
            'fermer',
            'rejoins',
            'quitte',
            'arrête',
            'arrete',
            'traduction',
            'anglais',
            'francais',
            'français',
            'sondage',
            'watch',
            'listen',
            'together',
            'captions',
            'sous',
            'titres',
            'screen',
            'ecran',
            'écran',
          }.contains(p)) {
            continue;
          }
          names.add(pretty);
        }
      }
    }
    return names;
  }
}
