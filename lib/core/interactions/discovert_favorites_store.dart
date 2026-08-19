import 'package:flutter/foundation.dart';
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
///
/// [ChangeNotifier] pour synchroniser l’étoile UI avec le store (Module 6).
class DiscovertFavoritesStore extends ChangeNotifier {
  DiscovertFavoritesStore._();
  static final DiscovertFavoritesStore instance = DiscovertFavoritesStore._();

  final List<DiscovertFavoriteItem> _items = [];

  List<DiscovertFavoriteItem> get itemsUnmodifiable =>
      List.unmodifiable(_items);

  /// Compat API — liste live (Store page).
  static List<DiscovertFavoriteItem> get items => instance._items;

  static bool isSaved(String id) => instance._isSaved(id);

  bool _isSaved(String id) => _items.any((e) => e.id == id);

  static void toggle(Publication post) => instance._toggle(post);

  void _toggle(Publication post) {
    if (!post.isDiscovert) return;
    toggleFromIds(
      id: post.id,
      title: post.discovertTitle ?? 'Discovert',
      caption: post.caption,
      mediaUrl: post.mediaUrl,
      authorName: post.authorName,
    );
  }

  static void toggleFromIds({
    required String id,
    required String title,
    required String caption,
    required String mediaUrl,
    required String authorName,
  }) {
    instance._toggleFromIds(
      id: id,
      title: title,
      caption: caption,
      mediaUrl: mediaUrl,
      authorName: authorName,
    );
  }

  void _toggleFromIds({
    required String id,
    required String title,
    required String caption,
    required String mediaUrl,
    required String authorName,
  }) {
    final index = _items.indexWhere((e) => e.id == id);
    if (index >= 0) {
      _items.removeAt(index);
    } else {
      _items.add(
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
    notifyListeners();
  }
}
