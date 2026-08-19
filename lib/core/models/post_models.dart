enum PublicationType { photo, longVideo, fuText, discovert }

/// Visual theme for FuText publications.
enum FuTextAesthetic {
  neonGlow,
  elegantWave,
  cyberMinimal,
  softGradient,
}

class Publication {
  const Publication({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.type,
    required this.caption,
    required this.mediaUrl,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.views,
    this.eventTime,
    this.fuTextAesthetic,
    this.discovertTitle,
    this.fromEndedLive = false,
    this.liveEndedAt,
    this.sourceLiveId,
  });

  final String id;
  final String authorName;
  final String authorAvatar;
  final PublicationType type;
  final String caption;
  final String mediaUrl;
  final int likes;
  final int comments;
  final int shares;
  final int views;
  final DateTime? eventTime;
  final FuTextAesthetic? fuTextAesthetic;
  final String? discovertTitle;

  /// Live terminé publié dans Home (VOD).
  final bool fromEndedLive;
  final DateTime? liveEndedAt;
  final String? sourceLiveId;

  bool get isFuText => type == PublicationType.fuText;
  bool get isDiscovert => type == PublicationType.discovert;
  bool get isLongVideo => type == PublicationType.longVideo;

  /// Corner accent frame for photo/video publications (Home chrome).
  bool get showPublicationCornerAccents =>
      type == PublicationType.photo || type == PublicationType.longVideo;
}

class RankingEntry {
  const RankingEntry({
    required this.name,
    required this.country,
    required this.likes,
    required this.rank,
    required this.avatarUrl,
  });

  final String name;
  final String country;
  final int likes;
  final int rank;
  final String avatarUrl;
}
