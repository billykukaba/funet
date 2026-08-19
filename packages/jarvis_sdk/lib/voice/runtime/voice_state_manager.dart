/// High-level voice runtime phases for the Jarvis foundation.
enum VoiceRuntimePhase {
  stopped,
  standby,
  listening,
  processing,
  responding,
  error,
}

/// Observable (callback-based) voice state — no Flutter dependency.
class VoiceStateManager {
  VoiceRuntimePhase _phase = VoiceRuntimePhase.stopped;
  String? _lastError;
  final List<void Function(VoiceRuntimePhase)> _listeners = [];

  VoiceRuntimePhase get phase => _phase;
  String? get lastError => _lastError;

  bool get isStopped => _phase == VoiceRuntimePhase.stopped;
  bool get isListening => _phase == VoiceRuntimePhase.listening;
  bool get isProcessing => _phase == VoiceRuntimePhase.processing;
  bool get isResponding => _phase == VoiceRuntimePhase.responding;
  bool get hasError => _phase == VoiceRuntimePhase.error;

  void addListener(void Function(VoiceRuntimePhase) listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function(VoiceRuntimePhase) listener) {
    _listeners.remove(listener);
  }

  bool transitionTo(VoiceRuntimePhase next, {String? error}) {
    if (!_canTransition(_phase, next)) return false;
    _phase = next;
    _lastError = next == VoiceRuntimePhase.error ? error : null;
    for (final l in List.of(_listeners)) {
      l(_phase);
    }
    return true;
  }

  void reset() {
    _phase = VoiceRuntimePhase.stopped;
    _lastError = null;
    for (final l in List.of(_listeners)) {
      l(_phase);
    }
  }

  bool _canTransition(VoiceRuntimePhase from, VoiceRuntimePhase to) {
    if (from == to) return true;
    switch (from) {
      case VoiceRuntimePhase.stopped:
        return to == VoiceRuntimePhase.standby ||
            to == VoiceRuntimePhase.listening ||
            to == VoiceRuntimePhase.error;
      case VoiceRuntimePhase.standby:
        return to == VoiceRuntimePhase.listening ||
            to == VoiceRuntimePhase.stopped ||
            to == VoiceRuntimePhase.error;
      case VoiceRuntimePhase.listening:
        return to == VoiceRuntimePhase.processing ||
            to == VoiceRuntimePhase.standby ||
            to == VoiceRuntimePhase.stopped ||
            to == VoiceRuntimePhase.responding ||
            to == VoiceRuntimePhase.error;
      case VoiceRuntimePhase.processing:
        return to == VoiceRuntimePhase.responding ||
            to == VoiceRuntimePhase.listening ||
            to == VoiceRuntimePhase.standby ||
            to == VoiceRuntimePhase.error ||
            to == VoiceRuntimePhase.stopped;
      case VoiceRuntimePhase.responding:
        return to == VoiceRuntimePhase.listening ||
            to == VoiceRuntimePhase.standby ||
            to == VoiceRuntimePhase.stopped ||
            to == VoiceRuntimePhase.error;
      case VoiceRuntimePhase.error:
        return to == VoiceRuntimePhase.standby ||
            to == VoiceRuntimePhase.listening ||
            to == VoiceRuntimePhase.stopped;
    }
  }
}
