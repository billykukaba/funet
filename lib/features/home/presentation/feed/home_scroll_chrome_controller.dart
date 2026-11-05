import 'package:flutter/foundation.dart';

/// Transparence / chrome Home selon le scroll (sans saut de layout).
///
/// Notifie peu souvent : le scroll ne doit pas reconstruire tout le feed.
class HomeScrollChromeController extends ChangeNotifier {
  HomeScrollChromeController._();

  static final HomeScrollChromeController instance =
      HomeScrollChromeController._();

  /// Plancher lisibilité (contraste > style).
  static const double minFactor = 0.72;

  /// 1 = lisible ; [minFactor] = discret pendant le scroll bas.
  double surfaceFactor = 1;

  var _interactionBoostUntil = DateTime.fromMillisecondsSinceEpoch(0);

  void onScrollDelta({required double delta, required double offset}) {
    if (offset < 48) {
      _setFactor(1);
      return;
    }
    if (DateTime.now().isBefore(_interactionBoostUntil)) {
      _setFactor(0.94);
      return;
    }
    // Pas plus doux : deltas plus petits + seuil large = moins de notifyListeners.
    if (delta > 2.5) {
      _setFactor((surfaceFactor - 0.028).clamp(minFactor, 1.0));
    } else if (delta < -2.5) {
      _setFactor((surfaceFactor + 0.04).clamp(minFactor, 1.0));
    }
  }

  void boostForInteraction([Duration hold = const Duration(seconds: 2)]) {
    _interactionBoostUntil = DateTime.now().add(hold);
    _setFactor(0.96);
  }

  void _setFactor(double next) {
    // Seuil large → moins de notifyListeners pendant le scroll.
    if ((next - surfaceFactor).abs() < 0.045) return;
    surfaceFactor = next;
    notifyListeners();
  }
}
