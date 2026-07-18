import 'package:flutter/material.dart';

/// Contrôle l'affichage de la barre de navigation basse.
class FunetBottomBarVisibility extends ChangeNotifier {
  FunetBottomBarVisibility._();

  static final FunetBottomBarVisibility instance = FunetBottomBarVisibility._();

  static const double scrollThreshold = 12;

  bool _visible = true;
  bool _autoHideActive = false;
  int _internalPageDepth = 0;

  bool get isVisible => _visible && _internalPageDepth == 0;
  bool get autoHideActive => _autoHideActive;
  bool get hasInternalPage => _internalPageDepth > 0;

  void setAutoHideActive(bool active) {
    if (_autoHideActive == active) return;
    _autoHideActive = active;
    if (!active && _internalPageDepth == 0) show();
  }

  void show() {
    if (_internalPageDepth > 0) return;
    if (!_visible) {
      _visible = true;
      notifyListeners();
    }
  }

  void hide() {
    if (_visible) {
      _visible = false;
      notifyListeners();
    }
  }

  /// Page interne (profil, conversation, Live, Fusion, détail…).
  void enterInternalPage() {
    _internalPageDepth++;
    if (_internalPageDepth == 1) {
      _visible = false;
      notifyListeners();
    }
  }

  /// Retour depuis une page interne — barre réaffichée.
  void exitInternalPage() {
    if (_internalPageDepth <= 0) return;
    _internalPageDepth--;
    if (_internalPageDepth == 0) {
      _visible = true;
      notifyListeners();
    }
  }

  void resetForTab(int index) {
    _internalPageDepth = 0;
    if (index == 0) {
      setAutoHideActive(true);
      _visible = true;
      notifyListeners();
      return;
    }
    if (index == 1) {
      // Flow active le mode auto-hide uniquement pour « Pour toi ».
      _visible = true;
      notifyListeners();
      return;
    }
    setAutoHideActive(false);
    _visible = true;
    notifyListeners();
  }

  bool handleScrollNotification(ScrollNotification notification) {
    if (!_autoHideActive || _internalPageDepth > 0) return false;
    if (notification.metrics.axis != Axis.vertical) return false;

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta.abs() < scrollThreshold) return false;

      if (delta > 0) {
        hide();
      } else {
        show();
      }
    }
    return false;
  }
}
