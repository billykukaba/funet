import 'package:flutter/foundation.dart';
import 'package:funet/core/models/post_models.dart';

/// Arrivée non disruptive des nouvelles publications Home (Module 5).
///
/// - Pendant le scroll : le catalogue [committed] ne change pas → pas de saut.
/// - Les nouveaux ids vont dans [pending] ; le chip invite à révéler.
/// - Au sommet : fusion immédiate et fluide (pas de chip obligatoire).
///
/// Ne classe pas le contenu — uniquement détection / rétention / insertion.
class HomeFeedArrivalController extends ChangeNotifier {
  HomeFeedArrivalController({
    this.nearTopThresholdPx = 48,
  });

  /// Offset sous lequel on considère « en haut » (intégration directe).
  final double nearTopThresholdPx;

  final List<Publication> _committed = [];
  final List<Publication> _pending = [];
  final Set<String> _seenIds = {};
  final Set<String> _justRevealedIds = {};

  double _scrollPixels = 0;
  bool _bootstrapped = false;

  List<Publication> get committed => List.unmodifiable(_committed);
  List<Publication> get pending => List.unmodifiable(_pending);
  int get pendingCount => _pending.length;
  bool get hasPending => _pending.isNotEmpty;
  bool get isNearTop => _scrollPixels <= nearTopThresholdPx;
  bool get bootstrapped => _bootstrapped;

  bool wasJustRevealed(String id) => _justRevealedIds.contains(id);

  void clearJustRevealed(String id) {
    if (_justRevealedIds.remove(id)) notifyListeners();
  }

  void clearAllJustRevealed() {
    if (_justRevealedIds.isEmpty) return;
    _justRevealedIds.clear();
    notifyListeners();
  }

  /// Premier chargement — fige le feed affiché.
  void bootstrap(List<Publication> source) {
    _committed
      ..clear()
      ..addAll(_dedupePreserveOrder(source));
    _pending.clear();
    _seenIds
      ..clear()
      ..addAll(_committed.map((p) => p.id));
    _justRevealedIds.clear();
    _bootstrapped = true;
    notifyListeners();
  }

  /// Met à jour la position de scroll (depuis le feed Home uniquement).
  void reportScrollPixels(double pixels) {
    _scrollPixels = pixels < 0 ? 0 : pixels;
  }

  /// Catalogue amont a changé (Live store, mock, API).
  ///
  /// N’injecte jamais dans [committed] si l’utilisateur n’est pas en haut.
  void syncCatalog(List<Publication> latest) {
    if (!_bootstrapped) {
      bootstrap(latest);
      return;
    }

    final newcomers = <Publication>[];
    for (final p in latest) {
      if (_seenIds.contains(p.id)) continue;
      if (_pending.any((x) => x.id == p.id)) continue;
      newcomers.add(p);
    }
    if (newcomers.isEmpty) return;

    if (isNearTop) {
      _insertFront(newcomers, markRevealed: true);
    } else {
      _pending.insertAll(0, newcomers);
      // Compteur discret — un seul notify.
      notifyListeners();
    }
  }

  /// Offre des publications « nouvelles » (simulateur / push) sans rebuild brutal.
  void offerIncoming(List<Publication> publications) {
    if (!_bootstrapped || publications.isEmpty) return;
    final fresh = <Publication>[];
    for (final p in publications) {
      if (_seenIds.contains(p.id)) continue;
      if (_pending.any((x) => x.id == p.id)) continue;
      if (_committed.any((x) => x.id == p.id)) continue;
      fresh.add(p);
    }
    if (fresh.isEmpty) return;

    if (isNearTop) {
      _insertFront(fresh, markRevealed: true);
    } else {
      _pending.insertAll(0, fresh);
      notifyListeners();
    }
  }

  /// L’utilisateur demande à voir les nouvelles publications.
  ///
  /// Retourne les ids intégrés (pour ancrage scroll).
  List<String> revealPending() {
    if (_pending.isEmpty) return const [];
    final revealed = List<Publication>.from(_pending);
    _pending.clear();
    _insertFront(revealed, markRevealed: true);
    return revealed.map((p) => p.id).toList(growable: false);
  }

  /// Ignore le pending sans l’insérer (état cohérent).
  void dismissPending() {
    if (_pending.isEmpty) return;
    for (final p in _pending) {
      _seenIds.add(p.id);
    }
    _pending.clear();
    notifyListeners();
  }

  void _insertFront(List<Publication> items, {required bool markRevealed}) {
    final ordered = _dedupePreserveOrder(items);
    if (ordered.isEmpty) return;
    for (final p in ordered) {
      _seenIds.add(p.id);
      if (markRevealed) _justRevealedIds.add(p.id);
    }
    _committed.insertAll(0, ordered);
    notifyListeners();
  }

  static List<Publication> _dedupePreserveOrder(List<Publication> source) {
    final seen = <String>{};
    final out = <Publication>[];
    for (final p in source) {
      if (!seen.add(p.id)) continue;
      out.add(p);
    }
    return out;
  }
}
