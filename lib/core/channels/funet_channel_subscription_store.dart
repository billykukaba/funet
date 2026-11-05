import 'package:flutter/foundation.dart';

/// Abonnements aux Chaînes — distinct du suivi personnel ([LocalRelationshipRepository]).
///
/// Stockage **en mémoire** (session). Pas de sync serveur.
class FunetChannelSubscriptionStore extends ChangeNotifier {
  FunetChannelSubscriptionStore._();

  static final FunetChannelSubscriptionStore instance =
      FunetChannelSubscriptionStore._();

  /// Clé : viewerUserId → set de channelId.
  final Map<String, Set<String>> _byViewer = {};

  @visibleForTesting
  void clearForTests() {
    _byViewer.clear();
    notifyListeners();
  }

  bool isSubscribed({
    required String viewerUserId,
    required String channelId,
  }) {
    return _byViewer[viewerUserId]?.contains(channelId) ?? false;
  }

  /// Idempotent.
  Future<void> subscribe({
    required String viewerUserId,
    required String channelId,
  }) async {
    final set = _byViewer.putIfAbsent(viewerUserId, () => <String>{});
    if (set.contains(channelId)) return;
    set.add(channelId);
    notifyListeners();
  }

  /// Idempotent.
  Future<void> unsubscribe({
    required String viewerUserId,
    required String channelId,
  }) async {
    final set = _byViewer[viewerUserId];
    if (set == null || !set.contains(channelId)) return;
    set.remove(channelId);
    notifyListeners();
  }
}
