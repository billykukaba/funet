/// Contexte Fusion minimal pour JARVIS (least context — pas de Flutter / pas de PII hors session).
///
/// Aligné avec `FusionSessionSnapshot` (jarvis-core `fusion_action.schemas`).
class FusionSessionContext {
  const FusionSessionContext({
    this.fusionId,
    this.fusionTitle,
    this.localUser,
    this.localRole = 'participant',
    this.viewingRoomId = 'main',
    this.viewingRoomName = 'Main Room',
    this.participants = const [],
    this.participantRoles = const {},
    this.rooms = const [],
    this.stagePrimary,
    this.stageParticipants = const [],
    this.activeActivityType,
    this.sharingActive = false,
    this.captionsActive = false,
    this.translationActive = false,
    this.preferredLanguage = 'fr',
    this.jarvisEnabled = true,
    this.surface = 'fusion',
    this.tasks = const [],
    this.decisions = const [],
    this.recentEvents = const [],
  });

  final String? fusionId;
  final String? fusionTitle;
  final String? localUser;
  /// host | coHost | participant | audience
  final String localRole;
  final String viewingRoomId;
  final String viewingRoomName;
  final List<String> participants;
  final Map<String, String> participantRoles;
  final List<FusionRoomSnapshot> rooms;
  final String? stagePrimary;
  final List<String> stageParticipants;
  final String? activeActivityType;
  final bool sharingActive;
  final bool captionsActive;
  final bool translationActive;
  final String preferredLanguage;
  final bool jarvisEnabled;
  /// home | chat | flow | fusion | me | creator | activities | notifications
  final String surface;
  final List<Map<String, Object?>> tasks;
  final List<Map<String, Object?>> decisions;
  final List<String> recentEvents;

  bool get isHost => localRole == 'host';
  bool get isCoHost => localRole == 'coHost';
  bool get canManageRooms => isHost || isCoHost;
  bool get canManageStage => isHost || isCoHost;
  bool get canManageParticipants => isHost || isCoHost;
  bool get canRemoveFromFusion => isHost;
  bool get canCreateActivities => isHost || isCoHost;

  FusionRoomSnapshot? roomByName(String name) {
    final n = name.trim().toLowerCase();
    for (final r in rooms) {
      if (r.name.toLowerCase() == n || r.id.toLowerCase() == n) return r;
    }
    for (final r in rooms) {
      if (r.name.toLowerCase().contains(n)) return r;
    }
    return null;
  }

  String? participantMatch(String name) {
    final n = name.trim().toLowerCase();
    for (final p in participants) {
      if (p.toLowerCase() == n) return p;
    }
    for (final p in participants) {
      if (p.toLowerCase().contains(n)) return p;
    }
    return null;
  }

  Map<String, String?> toExtras() => {
        'fusion_id': fusionId,
        'fusion_title': fusionTitle,
        'fusion_user': localUser,
        'fusion_role': localRole,
        'fusion_room_id': viewingRoomId,
        'fusion_room_name': viewingRoomName,
        'fusion_participants': participants.join(','),
        'fusion_stage': stagePrimary,
        'fusion_activity': activeActivityType,
        'fusion_sharing': sharingActive ? 'true' : 'false',
        'fusion_captions': captionsActive ? 'true' : 'false',
        'fusion_translation': translationActive ? 'true' : 'false',
        'fusion_lang': preferredLanguage,
        'fusion_jarvis': jarvisEnabled ? 'true' : 'false',
        'fusion_surface': surface,
      };

  /// Payload contract for JARVIS Core `FusionSessionSnapshot` / Universal Context.
  Map<String, Object?> toCorePayload() => {
        'fusion_id': fusionId,
        'title': fusionTitle,
        'local_user': localUser,
        'local_role': localRole,
        'viewing_room_id': viewingRoomId,
        'viewing_room_name': viewingRoomName,
        'participants': participants,
        'participant_roles': participantRoles,
        'rooms': rooms.map((r) => r.name).toList(),
        'breakout_rooms':
            rooms.where((r) => !r.isMain).map((r) => r.name).toList(),
        'stage_primary': stagePrimary,
        'stage_participants': stageParticipants,
        'active_activity': activeActivityType,
        'shared_content': sharingActive ? 'screen' : null,
        'captions_active': captionsActive,
        'translation_active': translationActive,
        'preferred_language': preferredLanguage,
        'recent_events': recentEvents,
        'tasks': tasks,
        'decisions': decisions,
        'jarvis_enabled': jarvisEnabled,
        'metadata': {
          'surface': surface,
        },
      };
}

class FusionRoomSnapshot {
  const FusionRoomSnapshot({
    required this.id,
    required this.name,
    this.isMain = false,
    this.participantCount = 0,
  });

  final String id;
  final String name;
  final bool isMain;
  final int participantCount;
}
