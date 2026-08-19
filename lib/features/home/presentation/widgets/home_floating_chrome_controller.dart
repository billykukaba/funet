import 'package:flutter/widgets.dart';

/// Opacité de la couche flottante Home (logo · S’abonner · search · alertes · store).
///
/// Scroll bas → fade vers 0 (contenu visible derrière).
/// Scroll haut → restauration progressive.
/// Sommet (`pixels ≈ 0`) → toujours opaque.
///
/// Indépendant de [FunetBottomBarVisibility] et du Module 1.
class HomeFloatingChromeController extends ChangeNotifier {
  HomeFloatingChromeController();

  /// Distance de scroll (px) pour passer de plein → invisible.
  static const double fadeDistancePx = 88;

  /// Remontée un peu plus vive (retour plus réactif).
  static const double restoreFactor = 0.78;

  /// Seuil sous lequel les hits passent au feed.
  static const double interactivityFloor = 0.08;

  /// Hystérésis anti-tremblement (px de delta ignorés).
  static const double deltaDeadzone = 0.6;

  double _opacity = 1;
  double get opacity => _opacity;

  bool get absorbsPointers => _opacity >= interactivityFloor;

  void reset() {
    if (_opacity == 1) return;
    _opacity = 1;
    notifyListeners();
  }

  void _setOpacity(double value) {
    final next = value.clamp(0.0, 1.0);
    if ((next - _opacity).abs() < 0.01) return;
    _opacity = next;
    notifyListeners();
  }

  /// Logique pure — utilisée par les tests et [handleScrollNotification].
  void applyScroll({required double pixels, required double delta}) {
    if (pixels <= 0.5) {
      _setOpacity(1);
      return;
    }
    if (delta.abs() < deltaDeadzone) return;

    if (delta > 0) {
      _setOpacity(_opacity - delta / fadeDistancePx);
    } else {
      _setOpacity(_opacity - delta / (fadeDistancePx * restoreFactor));
    }
  }

  /// À appeler depuis [NotificationListener] du fil Home uniquement.
  bool handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      applyScroll(
        pixels: notification.metrics.pixels,
        delta: notification.scrollDelta ?? 0,
      );
    } else if (notification.metrics.pixels <= 0.5) {
      _setOpacity(1);
    }
    return false;
  }
}
