import 'package:flutter/material.dart';

/// Contrôle l'affichage de la barre de navigation basse.
class FunetBottomBarVisibility extends ChangeNotifier {
  FunetBottomBarVisibility._();

  static final FunetBottomBarVisibility instance = FunetBottomBarVisibility._();

  static const double scrollThreshold = 12;

  bool _visible = true;
  bool _autoHideActive = false;

  /// Flow « Pour toi » : barre cachée sauf geste vers la vidéo précédente.
  bool _immersiveFeed = false;
  int _internalPageDepth = 0;

  bool get isVisible => _visible && _internalPageDepth == 0;
  bool get autoHideActive => _autoHideActive;
  bool get immersiveFeed => _immersiveFeed;
  bool get hasInternalPage => _internalPageDepth > 0;

  void setAutoHideActive(bool active) {
    if (_autoHideActive == active) return;
    _autoHideActive = active;
    if (!active && !_immersiveFeed && _internalPageDepth == 0) show();
  }

  /// Active le mode immersif feed (Flow) — barre masquée par défaut.
  void setImmersiveFeed(bool active) {
    if (_immersiveFeed == active) return;
    _immersiveFeed = active;
    if (active) {
      _autoHideActive = true;
      hide();
    } else if (_internalPageDepth == 0) {
      show();
    }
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
      // Flow immersif : rester masqué après un retour interne.
      _visible = !_immersiveFeed;
      notifyListeners();
    }
  }

  void resetForTab(int index) {
    _internalPageDepth = 0;
    _immersiveFeed = false;
    if (index == 0) {
      // Home : auto-hide au scroll, visible au départ.
      setAutoHideActive(true);
      _visible = true;
      notifyListeners();
      return;
    }
    if (index == 1) {
      // Flow : immersif activé par la page « Pour toi ».
      setAutoHideActive(false);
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

    if (_immersiveFeed) {
      return _handleImmersiveFeedScroll(notification);
    }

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

  /// Immersion Flow : next = hide ; geste précédent = show ; fin → hide si forward.
  bool _handleImmersiveFeedScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta.abs() < scrollThreshold * 0.55) return false;

      if (delta > 0) {
        // Défilement vers la vidéo suivante → immersion totale.
        hide();
      } else {
        // Geste vers la vidéo précédente → barre progressive.
        show();
      }
      return false;
    }

    if (notification is ScrollEndNotification) {
      // Après un geste, si on a repris le flux « next », rester masqué.
      // La prochaine update delta>0 masquera déjà ; ici on masque si
      // l’utilisateur s’est arrêté sans intention claire de revenir.
      final m = notification.metrics;
      if (m.axis == Axis.vertical && _visible) {
        // Laisse la barre visible brièvement si on est au début d’un snap
        // vers le précédent ; le prochain scroll « next » la cache.
      }
    }
    return false;
  }
}
