import 'dart:async';

import 'package:funet/core/voice/omni_speech_platform.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Mobile/desktop STT via speech_to_text package.
class OmniSpeechPlatformImpl implements OmniSpeechPlatform {
  OmniSpeechPlatformImpl() : _engine = SpeechToText();

  final SpeechToText _engine;
  bool _initialized = false;
  bool _permissionDenied = false;
  bool _listening = false;
  String _fault = '';
  void Function()? _cancelListen;

  @override
  Future<bool> initialize() async {
    if (_permissionDenied) return false;
    if (_initialized && _engine.isAvailable) return true;
    final available = await _engine.initialize();
    if (!available || !_engine.isAvailable) {
      _permissionDenied = true;
      return false;
    }
    _initialized = true;
    return true;
  }

  @override
  bool get isReady => _initialized && _engine.isAvailable && !_permissionDenied;

  @override
  bool get permissionDenied => _permissionDenied;

  @override
  bool get isListening => _listening;

  @override
  Future<ListenSessionResult> listenForUtterance({
    Duration silenceAfterSpeech = const Duration(milliseconds: 1000),
    Duration listenFor = const Duration(seconds: 45),
    String localeId = 'fr_FR',
    bool Function()? shouldContinue,
    OnSpeechDetected? onSpeechDetected,
  }) async {
    if (_listening) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.busy);
    }
    _listening = true;
    try {
      final completer = Completer<String?>();
      var latestWords = '';
      var dispatched = false;
      Timer? silenceTimer;

      void dispatch(String words) {
        if (dispatched || words.trim().isEmpty) return;
        dispatched = true;
        silenceTimer?.cancel();
        if (!completer.isCompleted) completer.complete(words.trim());
        unawaited(_engine.stop());
      }

      await _engine.listen(
    var cancelled = false;
    try {
      final completer = Completer<String?>();
      _cancelListen = () {
        cancelled = true;
        if (!completer.isCompleted) completer.complete(null);
      };
      var latestWords = '';
      var dispatched = false;
      Timer? silenceTimer;

      void dispatch(String words) {
        if (dispatched || words.trim().isEmpty) return;
        dispatched = true;
        silenceTimer?.cancel();
        if (!completer.isCompleted) completer.complete(words.trim());
        unawaited(_engine.stop());
      }

      await _engine.listen(
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (words.isEmpty) return;
          onSpeechDetected?.call();
          latestWords = words;
          silenceTimer?.cancel();
          silenceTimer = Timer(silenceAfterSpeech, () => dispatch(latestWords));
          if (result.finalResult) dispatch(words);
        },
        localeId: localeId,
        listenFor: listenFor,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );

      final text = await completer.future.timeout(
        listenFor,
        onTimeout: () => latestWords.trim().isEmpty ? null : latestWords.trim(),
      );

      if (!dispatched) await _engine.stop();
      if (cancelled) {
        return const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled);
      }
      if (text != null && text.isNotEmpty) {
        return ListenSessionResult(
          text: text,
          sessionEnd: ListenSessionEnd.utterance,
        );
      }
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.idle);
    } finally {
      _cancelListen = null;
      _listening = false;
    }
  }

  @override
  Future<void> stop() async {
    _listening = false;
    final cancel = _cancelListen;
    _cancelListen = null;
    cancel?.call();