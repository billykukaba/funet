/// Jarvis voice session phases — one transition at a time.
enum JarvisVoiceSessionPhase {
  idle,
  listening,
  processing,
  speaking,
  restarting,
}

/// Guards legal phase transitions for the continuous listen loop.
class JarvisVoiceSessionController {
  JarvisVoiceSessionPhase _phase = JarvisVoiceSessionPhase.idle;
  bool _restartScheduled = false;

  JarvisVoiceSessionPhase get phase => _phase;
  bool get restartScheduled => _restartScheduled;

  bool get isListeningMutex =>
      _phase == JarvisVoiceSessionPhase.listening ||
      _phase == JarvisVoiceSessionPhase.restarting;

  bool trySet(JarvisVoiceSessionPhase next) {
    if (_phase == next) return true;
    final allowed = _canTransition(_phase, next);
    if (!allowed) return false;
    _phase = next;
    if (next != JarvisVoiceSessionPhase.restarting) {
      _restartScheduled = false;
    }
    return true;
  }

  bool markRestartScheduled() {
    if (_restartScheduled) return false;
    _restartScheduled = true;
    return true;
  }

  void clearRestartScheduled() => _restartScheduled = false;

  static bool _canTransition(
    JarvisVoiceSessionPhase from,
    JarvisVoiceSessionPhase to,
  ) {
    switch (from) {
      case JarvisVoiceSessionPhase.idle:
        return to == JarvisVoiceSessionPhase.listening ||
            to == JarvisVoiceSessionPhase.restarting ||
            to == JarvisVoiceSessionPhase.processing;
      case JarvisVoiceSessionPhase.listening:
        return to == JarvisVoiceSessionPhase.processing ||
            to == JarvisVoiceSessionPhase.restarting ||
            to == JarvisVoiceSessionPhase.idle ||
            to == JarvisVoiceSessionPhase.speaking;
      case JarvisVoiceSessionPhase.processing:
        return to == JarvisVoiceSessionPhase.speaking ||
            to == JarvisVoiceSessionPhase.listening ||
            to == JarvisVoiceSessionPhase.restarting ||
            to == JarvisVoiceSessionPhase.idle;
      case JarvisVoiceSessionPhase.speaking:
        return to == JarvisVoiceSessionPhase.listening ||
            to == JarvisVoiceSessionPhase.restarting ||
            to == JarvisVoiceSessionPhase.idle;
      case JarvisVoiceSessionPhase.restarting:
        return to == JarvisVoiceSessionPhase.listening ||
            to == JarvisVoiceSessionPhase.idle;
    }
  }
}
