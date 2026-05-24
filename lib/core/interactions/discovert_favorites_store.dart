import 'package:funet/core/models/post_models.dart';

class DiscovertFavoriteItem {
  const DiscovertFavoriteItem({
    required this.id,
    required this.title,
    required this.caption,
    required this.mediaUrl,
    required this.authorName,
    required this.savedAt,
  });

  final String id;
  final String title;
  final String caption;
  final String mediaUrl;
  final String authorName;
  final DateTime savedAt;
}

/// Persists Discovert favorites for Store → Discovert favoris.
abstract final class DiscovertFavoritesStore {
  static final List<DiscovertFavoriteItem> items = [];

  static bool isSaved(String id) => items.any((e) => e.id == id);

  static void toggle(Publication post) {
    if (!post.isDiscovert) return;
    final index = items.indexWhere((e) => e.id == post.id);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.add(
        DiscovertFavoriteItem(
          id: post.id,
          title: post.discovertTitle ?? 'Discovert',
          caption: post.caption,
          mediaUrl: post.mediaUrl,
          authorName: post.authorName,
          savedAt: DateTime.now(),
        ),
      );
    }
  }

  static void toggleFromIds({
    required String id,
    required String title,
    required String caption,
    required String mediaUrl,
    required String authorName,
  }) {
    final index = items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.add(
        DiscovertFavoriteItem(
          id: id,
          title: title,
          caption: caption,
          mediaUrl: mediaUrl,
          authorName: authorName,
          savedAt: DateTime.now(),
        ),
      );
    }
  }
}
