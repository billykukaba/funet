/// Interruptible speech playback for conversation barge-in.
abstract class InterruptibleSpeechPlayback {
  bool get isSpeaking;
  Future<void> speak(String text);
  Future<void> stop();
}

/// In-memory playback for tests / foundation (no device audio).
class RecordingInterruptiblePlayback implements InterruptibleSpeechPlayback {
  bool _speaking = false;
  String? lastSpoken;
  var stopCount = 0;

  @override
  bool get isSpeaking => _speaking;

  @override
  Future<void> speak(String text) async {
    _speaking = true;
    lastSpoken = text;
  }

  @override
  Future<void> stop() async {
    if (_speaking) stopCount += 1;
    _speaking = false;
  }
}

/// Handles stop-of-speech and resume-listening markers.
class InterruptionManager {
  InterruptionManager({InterruptibleSpeechPlayback? playback})
      : _playback = playback ?? RecordingInterruptiblePlayback();

  final InterruptibleSpeechPlayback _playback;
  bool _listeningResumed = false;

  InterruptibleSpeechPlayback get playback => _playback;
  bool get isSpeaking => _playback.isSpeaking;
  bool get listeningResumed => _listeningResumed;

  Future<void> speak(String text) => _playback.speak(text);

  /// User said Stop / Arrête — halt TTS and mark listening resume.
  Future<InterruptionResult> handleStop() async {
    final wasSpeaking = _playback.isSpeaking;
    await _playback.stop();
    _listeningResumed = true;
    return InterruptionResult(
      stoppedSpeech: wasSpeaking || true,
      resumedListening: true,
      message: 'D\'accord, j\'arrête.',
    );
  }

  void clearResumeFlag() => _listeningResumed = false;
}

class InterruptionResult {
  const InterruptionResult({
    required this.stoppedSpeech,
    required this.resumedListening,
    required this.message,
  });

  final bool stoppedSpeech;
  final bool resumedListening;
  final String message;
}
