import 'package:flutter/foundation.dart';
import 'package:funet/core/data/funet_published_content_store.dart';
import 'package:funet/core/models/post_models.dart';

/// Actualisation douce du fil Home — bufferise les nouveaux contenus
/// tant que l’utilisateur n’est pas en haut, pour éviter tout saut.
class HomeFeedUpdateController extends ChangeNotifier {
  HomeFeedUpdateController._();

  static final HomeFeedUpdateController instance = HomeFeedUpdateController._();

  static const double softThresholdPx = 100;

  List<Publication> _visiblePastLives = const [];
  var _seeded = false;
  var pendingCount = 0;
  double _scrollOffset = 0;

  List<Publication> get visiblePastLives =>
      List.unmodifiable(_visiblePastLives);

  void reportScrollOffset(double offset) {
    _scrollOffset = offset < 0 ? 0 : offset;
  }

  /// À appeler quand [FunetPublishedContentStore] change.
  void syncFromStore() {
    final latest = FunetPublishedContentStore.instance.homePastLivePosts();
    if (!_seeded) {
      _visiblePastLives = List.of(latest);
      _seeded = true;
      pendingCount = 0;
      notifyListeners();
      return;
    }

    final knownIds = {
      ..._visiblePastLives.map((p) => p.id),
    };
    final newcomers =
        latest.where((p) => !knownIds.contains(p.id)).toList(growable: false);

    if (newcomers.isEmpty) {
      // Suppressions / réordonnancement hors viewport : aligne sans banner.
      if (_scrollOffset <= softThresholdPx) {
        _visiblePastLives = List.of(latest);
        pendingCount = 0;
        notifyListeners();
      }
      return;
    }

    if (_scrollOffset <= softThresholdPx) {
      _visiblePastLives = List.of(latest);
      pendingCount = 0;
      notifyListeners();
      return;
    }

    pendingCount += newcomers.length;
    notifyListeners();
  }

  /// L’utilisateur choisit de voir les nouvelles publications.
  void revealPending() {
    _visiblePastLives =
        FunetPublishedContentStore.instance.homePastLivePosts();
    pendingCount = 0;
    notifyListeners();
  }

  void dismissPendingCue() {
    // Conserve la position : intègre silencieusement dans le buffer visible
    // au prochain passage en haut, ou ignore le compteur.
    pendingCount = 0;
    notifyListeners();
  }
}
