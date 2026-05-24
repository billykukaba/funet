/// LIVE stream entry for Flow sub-feature.
class LiveStream {
  const LiveStream({
    required this.id,
    required this.title,
    required this.authorHandle,
    required this.authorAvatar,
    required this.topic,
    required this.mediaUrl,
    required this.viewerCount,
    required this.startedAt,
    required this.likeLabel,
    required this.durationMinutes,
  });

  final String id;
  final String title;
  final String authorHandle;
  final String authorAvatar;
  final String topic;
  final String mediaUrl;
  final int viewerCount;
  final DateTime startedAt;
  final String likeLabel;
  final int durationMinutes;

  String get startedAgoLabel {
    final diff = DateTime.now().difference(startedAt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return 'Il y a ${diff.inDays} j';
  }
}

class LiveComment {
  const LiveComment({
    required this.id,
    required this.author,
    required this.text,
    required this.isMine,
    required this.sentAt,
  });

  final String id;
  final String author;
  final String text;
  final bool isMine;
  final DateTime sentAt;
}
