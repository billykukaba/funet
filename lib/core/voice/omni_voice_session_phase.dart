/// Omni voice session phases — one transition at a time.
enum OmniVoiceSessionPhase {
  idle,
  listening,
  processing,
  speaking,
  restarting,
}

/// Guards legal phase transitions for the continuous listen loop.
class OmniVoiceSessionController {
  OmniVoiceSessionPhase _phase = OmniVoiceSessionPhase.idle;
  bool _restartScheduled = false;

  OmniVoiceSessionPhase get phase => _phase;
  bool get restartScheduled => _restartScheduled;

  bool get isListeningMutex =>
      _phase == OmniVoiceSessionPhase.listening ||
      _phase == OmniVoiceSessionPhase.restarting;

  bool trySet(OmniVoiceSessionPhase next) {
    if (_phase == next) return true;
    final allowed = _canTransition(_phase, next);
    if (!allowed) return false;
    _phase = next;
    if (next != OmniVoiceSessionPhase.restarting) {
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
    OmniVoiceSessionPhase from,
    OmniVoiceSessionPhase to,
  ) {
    switch (from) {
      case OmniVoiceSessionPhase.idle:
        return to == OmniVoiceSessionPhase.listening ||
            to == OmniVoiceSessionPhase.restarting ||
            to == OmniVoiceSessionPhase.processing;
      case OmniVoiceSessionPhase.listening:
        return to == OmniVoiceSessionPhase.processing ||
            to == OmniVoiceSessionPhase.restarting ||
            to == OmniVoiceSessionPhase.idle ||
            to == OmniVoiceSessionPhase.speaking;
      case OmniVoiceSessionPhase.processing:
        return to == OmniVoiceSessionPhase.speaking ||
            to == OmniVoiceSessionPhase.listening ||
            to == OmniVoiceSessionPhase.restarting ||
            to == OmniVoiceSessionPhase.idle;
      case OmniVoiceSessionPhase.speaking:
        return to == OmniVoiceSessionPhase.listening ||
            to == OmniVoiceSessionPhase.restarting ||
            to == OmniVoiceSessionPhase.idle;
      case OmniVoiceSessionPhase.restarting:
        return to == OmniVoiceSessionPhase.listening ||
            to == OmniVoiceSessionPhase.idle;
    }
  }
}
