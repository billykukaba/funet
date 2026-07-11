import 'dart:async';

/// How a single browser listen session ended.
enum ListenSessionEnd {
  utterance,
  idle,
  cancelled,
  error,
  busy,
}

/// Outcome of a single STT listen session.
class ListenSessionResult {
  const ListenSessionResult({
    this.text,
    this.endedUnexpectedly = false,
    this.permissionDenied = false,
    this.sessionEnd = ListenSessionEnd.idle,
  });

  final String? text;
  final bool endedUnexpectedly;
  final bool permissionDenied;
  final ListenSessionEnd sessionEnd;

  bool get hasText => text != null && text!.trim().isNotEmpty;

  bool get shouldRestart =>
      sessionEnd == ListenSessionEnd.idle ||
      (sessionEnd == ListenSessionEnd.error && !permissionDenied);
}

typedef OnSpeechDetected = void Function();

/// Non-web fallback — delegates to native speech_to_text.
abstract class JarvisSpeechPlatform {
  Future<bool> initialize();
  bool get isReady;
  bool get permissionDenied;
  bool get isListening;
  Future<ListenSessionResult> listenForUtterance({
    Duration silenceAfterSpeech = const Duration(milliseconds: 1000),
    Duration listenFor = const Duration(seconds: 45),
    String localeId = 'fr_FR',
    bool Function()? shouldContinue,
    OnSpeechDetected? onSpeechDetected,
  });
  Future<void> stop();
}
