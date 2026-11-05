import 'dart:async';

import 'package:funet/core/voice/omni_speech_platform.dart';
import 'package:funet/core/voice/omni_speech_platform_export.dart'
    as platform_export;
import 'package:funet/core/voice/voice_pipeline_log.dart';

export 'package:funet/core/voice/omni_speech_platform.dart'
    show ListenSessionEnd, ListenSessionResult, OnSpeechDetected;

/// Speech To Text — platform abstraction with Web-safe engine + listen mutex.
class SpeechToTextService {
  SpeechToTextService({OmniSpeechPlatform? platform})
      : _platform = platform ?? platform_export.createOmniSpeechPlatform();

  final OmniSpeechPlatform _platform;
  bool _permissionDenied = false;

  static const _initTimeout = Duration(seconds: 10);
  static const _cooldownAfterStop = Duration(milliseconds: 400);

  bool get isReady => _platform.isReady && !_permissionDenied;
  bool get permissionDenied => _permissionDenied || _platform.permissionDenied;
  bool get isListening => _platform.isListening;

  Future<bool> initialize() async {
    if (_permissionDenied) return false;
    VoicePipelineLog.sttInit();
    try {
      final ready = await _platform
          .initialize()
          .timeout(_initTimeout, onTimeout: () => false);
      if (!ready || _platform.permissionDenied) {
        _permissionDenied = true;
        return false;
      }
      VoicePipelineLog.sttAvailable();
      return true;
    } catch (error) {
      VoicePipelineLog.omniError(error);
      return false;
    }
  }

  Future<ListenSessionResult> listenForUtterance({
    Duration silenceAfterSpeech = const Duration(milliseconds: 1000),
    Duration listenFor = const Duration(seconds: 45),
    String localeId = 'fr_FR',
    bool Function()? shouldContinue,
    OnSpeechDetected? onSpeechDetected,
  }) async {
    if (shouldContinue != null && !shouldContinue()) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled);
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
        fault: _platform.captureFault,
      );
    }
    if (_platform.isListening) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.busy);
    }

    VoicePipelineLog.sttListeningStarted();

    final result = await _platform.listenForUtterance(
      silenceAfterSpeech: silenceAfterSpeech,
      listenFor: listenFor,
      localeId: localeId,
      shouldContinue: shouldContinue,
      onSpeechDetected: onSpeechDetected,
    );

    if (result.permissionDenied) {
      _permissionDenied = true;
    }

    if (result.hasText) {
      VoicePipelineLog.sttResult(result.text!);
    }

    return result;
  }

  Future<void> stop() async {
    try {
      await _platform.stop();
      await Future<void>.delayed(_cooldownAfterStop);
    } catch (error) {
      VoicePipelineLog.omniError(error);
    }
  }
}
