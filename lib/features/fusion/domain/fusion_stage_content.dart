/// Contenu affiché sur le Stage Fusion (simulé — pas de MediaStream).
enum FusionStageContentType {
  empty,
  participant,
  screen,
  photo,
  video,
  document,
}

extension FusionStageContentTypeLabel on FusionStageContentType {
  String get labelFr {
    switch (this) {
      case FusionStageContentType.empty:
        return 'Vide';
      case FusionStageContentType.participant:
        return 'Participant';
      case FusionStageContentType.screen:
        return 'Écran partagé';
      case FusionStageContentType.photo:
        return 'Photo';
      case FusionStageContentType.video:
        return 'Vidéo';
      case FusionStageContentType.document:
        return 'Document';
    }
  }
}

class FusionStageContent {
  FusionStageContent({
    required this.id,
    required this.type,
    required this.owner,
    this.title,
    this.subtitle,
    this.active = true,
    this.previewSeed,
  });

  final String id;
  final FusionStageContentType type;
  final String owner;
  String? title;
  String? subtitle;
  bool active;
  /// Seed local pour aperçu simulé (picsum).
  final int? previewSeed;

  String get labelFr => type.labelFr;
}
