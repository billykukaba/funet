import 'package:flutter/material.dart';

/// Navigation principale FUNET — toujours présente sur les onglets racine.
///
/// Scroll DOWN → opacité progressive (icônes + ligne synchronisées).
/// Scroll UP → retour progressif à l’opacité pleine.
/// Pages internes → barre masquée (profondeur de route).
///
/// Jamais disparition au scroll : floor [dimmedOpacity].
class FunetBottomBarVisibility extends ChangeNotifier {
  FunetBottomBarVisibility._();

  static final FunetBottomBarVisibility instance = FunetBottomBarVisibility._();

  /// Distance de scroll (px) pour aller de plein → très transparent.
  static const double fadeDistancePx = 96;

  /// Opacité minimale — toujours perceptible (jamais 0).
  static const double dimmedOpacity = 0.28;

  static const double fullOpacity = 1.0;

  bool _visible = true;
  bool _scrollFadeActive = false;
  bool _immersiveFeed = false;
  int _internalPageDepth = 0;

  /// 0 = plein · 1 = dimmed.
  double _fadeT = 0;
  double _navOpacity = fullOpacity;

  /// Visible sur les onglets racine (masquée uniquement en page interne).
  bool get isVisible => _visible && _internalPageDepth == 0;

  /// Opacité partagée icônes + ligne (1.0 → ~0.28).
  double get navOpacity =>
      isVisible ? _navOpacity.clamp(dimmedOpacity, fullOpacity) : 0.0;

  bool get scrollFadeActive => _scrollFadeActive;
  bool get autoHideActive => _scrollFadeActive;
  bool get immersiveFeed => _immersiveFeed;
  bool get hasInternalPage => _internalPageDepth > 0;

  /// Active la réaction au scroll (tous les onglets principaux).
  void setScrollFadeActive(bool active) {
    if (_scrollFadeActive == active) return;
    _scrollFadeActive = active;
    if (!active && _internalPageDepth == 0) {
      _setFadeT(0);
    }
  }

  /// Compat : ancien auto-hide → fade d’opacité (jamais disparition).
  void setAutoHideActive(bool active) => setScrollFadeActive(active);

  /// Flow « Pour toi » : même fade, plus de masquage total.
  void setImmersiveFeed(bool active) {
    if (_immersiveFeed == active) return;
    _immersiveFeed = active;
    if (active) {
      _scrollFadeActive = true;
    }
    if (_internalPageDepth == 0) {
      _visible = true;
      if (!active) _setFadeT(0);
      notifyListeners();
    }
  }

  void show() {
    if (_internalPageDepth > 0) return;
    var changed = false;
    if (!_visible) {
      _visible = true;
      changed = true;
    }
    if (_fadeT != 0 || _navOpacity < fullOpacity) {
      _fadeT = 0;
      _navOpacity = fullOpacity;
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// Ne masque plus au scroll — applique le floor transparent.
  void hide() {
    if (_internalPageDepth > 0) return;
    if (_scrollFadeActive || _immersiveFeed) {
      _setFadeT(1);
    }
  }

  void enterInternalPage() {
    _internalPageDepth++;
    if (_internalPageDepth == 1) {
      _visible = false;
      notifyListeners();
    }
  }

  void exitInternalPage() {
    if (_internalPageDepth <= 0) return;
    _internalPageDepth--;
    if (_internalPageDepth == 0) {
      _visible = true;
      _setFadeT(0);
      notifyListeners();
    }
  }

  void resetForTab(int index) {
    _internalPageDepth = 0;
    _immersiveFeed = false;
    _visible = true;
    _fadeT = 0;
    _navOpacity = fullOpacity;
    // Tous les onglets principaux : même comportement X-like.
    setScrollFadeActive(true);
    notifyListeners();
  }

  void _setFadeT(double t) {
    final nextT = t.clamp(0.0, 1.0);
    final nextOpacity =
        fullOpacity + (dimmedOpacity - fullOpacity) * nextT;
    if ((nextT - _fadeT).abs() < 0.008 &&
        (nextOpacity - _navOpacity).abs() < 0.008) {
      return;
    }
    _fadeT = nextT;
    _navOpacity = nextOpacity;
    notifyListeners();
  }

  bool handleScrollNotification(ScrollNotification notification) {
    if (!_scrollFadeActive || _internalPageDepth > 0) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta == 0) return false;

      // Scroll bas (contenu monte) → fade ; scroll haut → restore.
      if (delta > 0) {
        _setFadeT(_fadeT + delta / fadeDistancePx);
      } else {
        _setFadeT(_fadeT + delta / (fadeDistancePx * 0.72));
      }
    }
    return false;
  }
}
