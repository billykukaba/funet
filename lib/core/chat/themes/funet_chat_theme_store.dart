import 'package:flutter/foundation.dart';
import 'package:funet/core/chat/themes/funet_chat_theme.dart';

/// Store des thèmes conversationnels animés FUNET.
///
/// Premier thème ([FunetChatThemeId.premiumAbstract]) actif par défaut.
/// Transitions de thème fluides via [transitionT] + [previousId].
class FunetChatThemeStore extends ChangeNotifier {
  FunetChatThemeStore._();
  static final instance = FunetChatThemeStore._();

  FunetChatThemeId _activeId = FunetChatThemeId.premiumAbstract;
  FunetChatThemeId? _previousId;
  final Map<String, FunetChatThemeId> _byConversation = {};

  /// Pulse discret pour micro-réaction du fond (0..1).
  double _pulse = 0;
  double get pulse => _pulse;

  /// Progression de transition thème (1 = thème actif seul).
  double _transitionT = 1;
  double get transitionT => _transitionT;
  FunetChatThemeId? get previousId => _previousId;

  /// Phase lente d’ambiance (0..1) — mise à jour ~4 Hz, pas chaque frame fond.
  double _ambientPhase = 0.2;
  double get ambientPhase => _ambientPhase;

  DateTime? _lastAmbientTick;

  FunetChatThemeId get activeId => _activeId;
  FunetChatTheme get active => FunetChatTheme.byId(_activeId);

  FunetChatTheme themeForConversation(String? conversationId) {
    if (conversationId != null && conversationId.isNotEmpty) {
      final id = _byConversation[conversationId];
      if (id != null) return FunetChatTheme.byId(id);
    }
    return active;
  }

  FunetChatThemeId idForConversation(String? conversationId) {
    if (conversationId != null && conversationId.isNotEmpty) {
      return _byConversation[conversationId] ?? _activeId;
    }
    return _activeId;
  }

  void setActive(FunetChatThemeId id) {
    if (_activeId == id) return;
    _beginTransition(id);
  }

  void setForConversation(String conversationId, FunetChatThemeId id) {
    _byConversation[conversationId] = id;
    if (_activeId == id && _transitionT >= 1) {
      notifyListeners();
      return;
    }
    _beginTransition(id);
  }

  void _beginTransition(FunetChatThemeId id) {
    _previousId = _activeId;
    _activeId = id;
    _transitionT = 0;
    notifyListeners();
    _runTransition();
  }

  Future<void> _runTransition() async {
    const steps = 12;
    const stepMs = 32; // ~380ms total
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: stepMs));
      _transitionT = i / steps;
      notifyListeners();
    }
    _previousId = null;
    _transitionT = 1;
    notifyListeners();
  }

  /// Avance l’ambiance lentement (appelé depuis le fond, throttlé).
  void tickAmbient([double delta = 0.02]) {
    final now = DateTime.now();
    if (_lastAmbientTick != null &&
        now.difference(_lastAmbientTick!) < const Duration(milliseconds: 220)) {
      return;
    }
    _lastAmbientTick = now;
    _ambientPhase = (_ambientPhase + delta) % 1.0;
    notifyListeners();
  }

  /// Micro-onde fond (envoi / réaction) — décroît automatiquement.
  void triggerPulse([double strength = 1]) {
    _pulse = strength.clamp(0.0, 1.0);
    notifyListeners();
    Future<void>.delayed(const Duration(milliseconds: 80), () {
      _pulse = 0;
      notifyListeners();
    });
  }

  @visibleForTesting
  void debugReset() {
    _activeId = FunetChatThemeId.premiumAbstract;
    _previousId = null;
    _transitionT = 1;
    _byConversation.clear();
    _pulse = 0;
    _ambientPhase = 0.2;
  }
}
