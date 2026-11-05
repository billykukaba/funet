import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';

/// Room Fusion (Main ou Breakout) — état local/simulé.
class FusionRoom {
  FusionRoom({
    required this.id,
    required this.name,
    required this.isMain,
    this.capacity,
    this.createdBy,
    Set<String>? stageParticipantIds,
    this.primaryStageId,
    this.closed = false,
    this.sharedContent,
    this.activity,
  }) : stageParticipantIds = {...?stageParticipantIds};

  static const String mainId = 'main';

  final String id;
  String name;
  final bool isMain;
  int? capacity;
  final String? createdBy;
  final Set<String> stageParticipantIds;
  String? primaryStageId;
  bool closed;

  /// Contenu partagé sur le Stage (écran / photo / vidéo / fichier).
  FusionStageContent? sharedContent;

  /// Activité principale de cette room uniquement.
  FusionActivity? activity;

  bool get isBreakout => !isMain;

  int get stageCount => stageParticipantIds.length;

  FusionRoom copy() => FusionRoom(
        id: id,
        name: name,
        isMain: isMain,
        capacity: capacity,
        createdBy: createdBy,
        stageParticipantIds: stageParticipantIds,
        primaryStageId: primaryStageId,
        closed: closed,
        sharedContent: sharedContent,
        activity: activity,
      );
}
