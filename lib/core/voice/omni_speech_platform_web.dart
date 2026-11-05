// Web-only STT implementation — loaded via conditional export in
// omni_speech_platform_export.dart (`if (dart.library.html)`).
// `dart:html` / `dart:js_util` are required here for SpeechRecognition;
// they are never imported on mobile or desktop builds.
// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:js_util' as js_util;

import 'package:funet/core/voice/omni_speech_platform.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Web SpeechRecognition engine — safe browser Event handling, listen mutex.
class OmniWebSpeechEngine implements OmniSpeechPlatform {
  html.SpeechRecognition? _recognition;
  bool _initialized = false;
  bool _permissionDenied = false;
  bool _listenMutex = false;
  String _fault = '';
  void Function()? _cancelSession;
  StreamSubscription<html.Event>? _resultSub;
  StreamSubscription<html.Event>? _endSub;
  StreamSubscription<html.Event>? _errorSub;
  StreamSubscription<html.Event>? _startSub;

  static const _preStartDelay = Duration(milliseconds: 350);
  static const _postStopDelay = Duration(milliseconds: 350);

  @override
  bool get isReady => _initialized && !_permissionDenied;

  @override
  bool get permissionDenied => _permissionDenied;

  @override
  String get captureFault => _fault;

  @override
  bool get isListening => _listenMutex;

  @override
  Future<bool> initialize() async {
    if (_permissionDenied) return false;
    if (_initialized) return true;

    if (!html.SpeechRecognition.supported) {
      _fault = 'absent';
      _permissionDenied = true;
      return false;
    }

    try {
      _recognition = html.SpeechRecognition();
      _initialized = _recognition != null;
      return _initialized;
    } catch (error) {
      VoicePipelineLog.omniError('WEB_STT_INIT: $error');
      _permissionDenied = true;
      return false;
    }
  }

  @override
  Future<ListenSessionResult> listenForUtterance({
    Duration silenceAfterSpeech = const Duration(milliseconds: 1000),
    Duration listenFor = const Duration(seconds: 45),
    String localeId = 'fr_FR',
    bool Function()? shouldContinue,
    void Function()? onSpeechDetected,
  }) async {
    if (_listenMutex) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.busy);
    }
    if (_permissionDenied) {
      return const ListenSessionResult(
        permissionDenied: true,
        sessionEnd: ListenSessionEnd.error,
      );
    }
    if (!isReady && !await initialize()) {
      return ListenSessionResult(
        permissionDenied: _permissionDenied,
        sessionEnd: ListenSessionEnd.error,
      );
    }
    if (shouldContinue != null && !shouldContinue()) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled);
    }

    _listenMutex = true;
    final recognition = _recognition!;

    await _cancelSubscriptions();
    try {
      await _safeStop(recognition);
      await Future<void>.delayed(_preStartDelay);
    } catch (_) {}

    final completer = Completer<ListenSessionResult>();
    var latestWords = '';
    var dispatched = false;
    var speechNotified = false;
    var sessionError = false;
    Timer? silenceTimer;
    Timer? listenTimer;

    void finish(ListenSessionResult result) {
      silenceTimer?.cancel();
      listenTimer?.cancel();
      if (!completer.isCompleted) completer.complete(result);
    }

    _cancelSession = () {
      finish(const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled));
      unawaited(_safeStop(recognition));
    };

    void dispatch(String words) {
      if (dispatched || words.trim().isEmpty) return;
      dispatched = true;
      silenceTimer?.cancel();
      finish(
        ListenSessionResult(
          text: words.trim(),
          sessionEnd: ListenSessionEnd.utterance,
        ),
      );
      unawaited(_safeStop(recognition));
    }

    void onResult(html.Event event) {
      if (shouldContinue != null && !shouldContinue()) {
        finish(const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled));
        unawaited(_safeStop(recognition));
        return;
      }

      final results = js_util.getProperty(event, 'results');
      if (results == null) return;

      final length = js_util.getProperty(results, 'length') as int? ?? 0;
      if (length == 0) return;

      final lastIndex = length - 1;
      final result = js_util.callMethod(results, 'item', [lastIndex]);
      if (result == null) return;

      final isFinal = js_util.getProperty(result, 'isFinal') == true;
      final alt = js_util.callMethod(result, 'item', [0]);
      final transcript =
          (js_util.getProperty(alt, 'transcript') as String?)?.trim() ?? '';
      if (transcript.isEmpty) return;

      if (!speechNotified) {
        speechNotified = true;
        onSpeechDetected?.call();
      }

      latestWords = transcript;
      silenceTimer?.cancel();
      silenceTimer = Timer(silenceAfterSpeech, () => dispatch(latestWords));

      if (isFinal) dispatch(transcript);
    }

    void onEnd(html.Event event) {
      if (dispatched) return;
      if (sessionError) {
        finish(
          const ListenSessionResult(
            endedUnexpectedly: true,
            sessionEnd: ListenSessionEnd.error,
          ),
        );
        return;
      }
      if (latestWords.trim().isNotEmpty) {
        dispatch(latestWords.trim());
        return;
      }
      finish(const ListenSessionResult(sessionEnd: ListenSessionEnd.idle));
    }

    void onError(html.Event event) {
      sessionError = true;
      final message = _extractBrowserError(event);
      if (_isPermissionError(message)) {
        _fault = 'denied';
        _permissionDenied = true;
      } else if (message.toLowerCase().contains('audio') || message.toLowerCase().contains('no-speech')) {
        if (!message.toLowerCase().contains('no-speech')) _fault = 'absent';
      } else {
        _fault = 'error';
      }
      VoicePipelineLog.omniError('WEB_STT: $message');
      if (!dispatched && !completer.isCompleted) {
        finish(
          ListenSessionResult(
            endedUnexpectedly: true,
            permissionDenied: _permissionDenied,
            sessionEnd: ListenSessionEnd.error,
            fault: _fault,
          ),
        );
      }
      unawaited(_safeStop(recognition));
    }

    try {
      recognition.lang = localeId.replaceAll('_', '-');
      recognition.interimResults = true;
      recognition.continuous = true;

      _resultSub = recognition.onResult.listen(onResult);
      _endSub = recognition.onEnd.listen(onEnd);
      _errorSub = recognition.onError.listen(onError);
      _startSub = recognition.onStart.listen((_) {});

      recognition.start();

      listenTimer = Timer(listenFor, () {
        if (dispatched) return;
        if (latestWords.trim().isNotEmpty) {
          dispatch(latestWords.trim());
        } else {
          finish(const ListenSessionResult(sessionEnd: ListenSessionEnd.idle));
          unawaited(_safeStop(recognition));
        }
      });

      final result = await completer.future;
      await Future<void>.delayed(_postStopDelay);
      return result;
    } catch (error) {
      VoicePipelineLog.omniError('WEB_STT_LISTEN: $error');
      return ListenSessionResult(
        endedUnexpectedly: true,
        permissionDenied: _permissionDenied,
        sessionEnd: ListenSessionEnd.error,
      );
    } finally {
      _cancelSession = null;
      listenTimer?.cancel();
      silenceTimer?.cancel();
      await _cancelSubscriptions();
      _listenMutex = false;
    }
  }

  @override
  Future<void> stop() async {
    final cancel = _cancelSession;
    _cancelSession = null;
    cancel?.call();
    if (_recognition == null) return;
    await _safeStop(_recognition!);
    await _cancelSubscriptions();
    await Future<void>.delayed(_postStopDelay);
    _listenMutex = false;
  }

  Future<void> _safeStop(html.SpeechRecognition recognition) async {
    try {
      recognition.stop();
    } catch (_) {
      try {
        recognition.abort();
      } catch (_) {}
    }
  }

  Future<void> _cancelSubscriptions() async {
    await _resultSub?.cancel();
    await _endSub?.cancel();
    await _errorSub?.cancel();
    await _startSub?.cancel();
    _resultSub = null;
    _endSub = null;
    _errorSub = null;
    _startSub = null;
  }

  static String _extractBrowserError(dynamic event) {
    if (event is html.SpeechRecognitionError) {
      return event.error ?? event.message ?? 'speech_error';
    }
    try {
      final error = js_util.getProperty(event, 'error');
      if (error != null) return error.toString();
      final message = js_util.getProperty(event, 'message');
      if (message != null) return message.toString();
    } catch (_) {}
    return event?.toString() ?? 'unknown_speech_error';
  }

  static bool _isPermissionError(String message) {
    final lower = message.toLowerCase();
    return lower.contains('not-allowed') ||
        lower.contains('permission') ||
        lower.contains('denied');
  }
}

OmniSpeechPlatform createOmniSpeechPlatform() => OmniWebSpeechEngine();
