import 'package:funet/core/models/publication_badge_kind.dart';

/// Contenu court horizontal dans Home (Flow / Short Live / Annonce).
enum HomeShortClipKind { flow, shortLive, announcement }

class HomeShortClip {
  const HomeShortClip({
    required this.id,
    required this.kind,
    required this.mediaUrl,
    required this.author,
    required this.authorUsername,
    required this.caption,
    required this.likeLabel,
    required this.commentLabel,
    this.shareLabel = '',
    this.publishedAt,
  });

  final String id;
  final HomeShortClipKind kind;
  final String mediaUrl;
  final String author;
  final String authorUsername;
  final String caption;
  final String likeLabel;
  final String commentLabel;
  final String shareLabel;
  final DateTime? publishedAt;

  PublicationBadgeKind get badgeKind => switch (kind) {
        HomeShortClipKind.flow => PublicationBadgeKind.flow,
        HomeShortClipKind.shortLive => PublicationBadgeKind.shortLive,
        HomeShortClipKind.announcement => PublicationBadgeKind.announcement,
      };

  DateTime get resolvedPublishedAt {
    if (publishedAt != null) return publishedAt!;
    final h = id.hashCode.abs();
    return DateTime.now().subtract(Duration(minutes: 10 + (h % 400)));
  }
}
