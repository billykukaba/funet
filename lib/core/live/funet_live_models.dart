/// Cycle de vie d'un Live FUNET.
enum FunetLiveStatus {
  scheduled,
  live,
  ending,
  processing,
  published,
  deleted,
}

/// Session Live côté host (mock local — prêt pour branchement Core).
class FunetLiveSession {
  const FunetLiveSession({
    required this.id,
    required this.title,
    required this.authorName,
    required this.authorAvatar,
    required this.mediaUrl,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.viewerCount = 0,
    this.participantIds = const [],
    this.publishedPublicationId,
  });

  final String id;
  final String title;
  final String authorName;
  final String authorAvatar;
  final String mediaUrl;
  final FunetLiveStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int viewerCount;
  final List<String> participantIds;
  final String? publishedPublicationId;

  bool get isLive => status == FunetLiveStatus.live;
  bool get isSeekable =>
      status == FunetLiveStatus.published || status == FunetLiveStatus.processing;

  Duration get elapsed {
    final end = endedAt ?? DateTime.now();
    return end.difference(startedAt);
  }

  FunetLiveSession copyWith({
    String? id,
    String? title,
    String? authorName,
    String? authorAvatar,
    String? mediaUrl,
    FunetLiveStatus? status,
    DateTime? startedAt,
    DateTime? endedAt,
    int? viewerCount,
    List<String>? participantIds,
    String? publishedPublicationId,
  }) {
    return FunetLiveSession(
      id: id ?? this.id,
      title: title ?? this.title,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      viewerCount: viewerCount ?? this.viewerCount,
      participantIds: participantIds ?? this.participantIds,
      publishedPublicationId:
          publishedPublicationId ?? this.publishedPublicationId,
    );
  }
}
