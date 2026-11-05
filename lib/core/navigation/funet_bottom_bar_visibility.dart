import 'package:flutter/material.dart';

/// Contrôle l'affichage de la barre de navigation basse.
class FunetBottomBarVisibility extends ChangeNotifier {
  FunetBottomBarVisibility._();

  static final FunetBottomBarVisibility instance = FunetBottomBarVisibility._();

  /// Cumul descendant avant de masquer la barre Home.
  static const double hideThreshold = 48;

  /// Cumul montant avant de la réafficher. Plus haut que [hideThreshold]
  /// pour ignorer les micro-rebonds, assez bas pour un geste normal.
  static const double showThreshold = 72;

  /// Alias historique du seuil de masquage.
  static const double scrollThreshold = hideThreshold;

  bool _visible = true;
  bool _autoHideActive = false;
  double _accumulatedDelta = 0;

  /// Flow « Pour toi » : barre cachée sauf geste vers la vidéo précédente.
  bool _immersiveFeed = false;

  /// Vrai seulement quand l’onglet affiché est Flow (index 1).
  /// IndexedStack garde la page vivante sous les autres onglets.
  bool _flowTabActive = false;
  int _internalPageDepth = 0;

  bool get isVisible => _visible && _internalPageDepth == 0;

  /// Cumul de la direction courante (tests et diagnostic).
  double get debugAccumulatedDelta => _accumulatedDelta;
  bool get autoHideActive => _autoHideActive;
  bool get immersiveFeed => _immersiveFeed;
  bool get flowTabActive => _flowTabActive;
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
    _flowTabActive = index == 1;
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

    if (notification.depth != 0) return false;

    if (notification is ScrollUpdateNotification) {
      _applyHomeScrollDelta(
        notification.scrollDelta ?? 0,
        pixels: notification.metrics.pixels,
        minExtent: notification.metrics.minScrollExtent,
      );
    } else if (notification is ScrollEndNotification) {
      _accumulatedDelta = 0;
    }
    return false;
  }

  /// Remet Home dans l’état initial utilisé par les tests de scroll.
  void debugResetForHomeScrollTests() {
    _internalPageDepth = 0;
    _immersiveFeed = false;
    _autoHideActive = true;
    _visible = true;
    _accumulatedDelta = 0;
    _flowTabActive = false;
    notifyListeners();
  }

  void debugApplyHomeScrollDelta(double delta, {double? pixels}) {
    _applyHomeScrollDelta(delta, pixels: pixels);
  }

  void debugApplyHomeScrollIdle() {
    _accumulatedDelta = 0;
  }

  void _applyHomeScrollDelta(
    double delta, {
    double? pixels,
    double minExtent = 0,
  }) {
    if (pixels != null && pixels <= minExtent) {
      _accumulatedDelta = 0;
      show();
      return;
    }
    if (delta == 0) return;

    if (_accumulatedDelta == 0 || _accumulatedDelta.sign == delta.sign) {
      _accumulatedDelta += delta;
    } else {
      _accumulatedDelta = delta;
    }

    if (_accumulatedDelta >= hideThreshold) {
      hide();
    } else if (_accumulatedDelta <= -showThreshold) {
      show();
    }
  }

  /// Immersion Flow : next = hide ; geste précédent = show ; fin → hide si forward.
  bool _handleImmersiveFeedScroll(ScrollNotification notification) {
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      // Seuil par image du flux Flow — indépendant du cumul Home.
      if (delta.abs() < 6.6) return false;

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
