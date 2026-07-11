import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:funet/core/voice/jarvis_voice_config.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Text To Speech for Jarvis — lazy plugin init, natural_fast profile.
class TextToSpeechService {
  TextToSpeechService({FlutterTts? tts}) : _injectedTts = tts;

  final FlutterTts? _injectedTts;
  FlutterTts? _tts;
  bool _configured = false;
  bool _speaking = false;

  static const _warmUpTimeout = Duration(seconds: 8);

  bool get isReady => _configured;
  bool get isSpeaking => _speaking;

  FlutterTts get _engine => _injectedTts ?? (_tts ??= FlutterTts());

  Future<void> warmUp() async {
    if (_configured) return;

    await _configure().timeout(
      _warmUpTimeout,
      onTimeout: () {
        throw TimeoutException('TTS configure timeout');
      },
    );
    _configured = true;
  }

  Future<void> _configure() async {
    await _engine.setLanguage(JarvisVoiceConfig.language);
    await _engine.setSpeechRate(JarvisVoiceConfig.speechRate);
    await _engine.setVolume(JarvisVoiceConfig.volume);
    await _engine.setPitch(JarvisVoiceConfig.pitch);

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _engine.setSharedInstance(true);
    }
  }

  Future<void> speakAndWait(String text) async {
    final prepared = _prepareText(text);
    if (prepared.isEmpty) return;

    try {
      await warmUp();
    } catch (error) {
      return;
    }

    if (_speaking) {
      await _engine.stop();
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }

    _speaking = true;
    VoicePipelineLog.ttsStarted();

    final completer = Completer<void>();
    var completed = false;

    void finish() {
      if (completed) return;
      completed = true;
      if (!completer.isCompleted) completer.complete();
    }

    _engine.setCompletionHandler(finish);
    _engine.setCancelHandler(finish);

    try {
      await _engine.speak(prepared);
      await completer.future.timeout(
        JarvisVoiceConfig.speakTimeoutFor(prepared),
        onTimeout: finish,
      );
    } catch (_) {
      finish();
    } finally {
      _speaking = false;
      VoicePipelineLog.ttsFinished();
    }
  }

  Future<void> stop() async {
    if (!_speaking) return;
    _speaking = false;
    await _engine.stop();
  }

  static String _prepareText(String text) {
    var out = text.trim();
    if (out.isEmpty) return out;

    out = out
        .replaceAll(RegExp(r'[…]+'), '.')
        .replaceAll(RegExp(r'\.{2,}'), '.')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(
          RegExp(r'\s*([,.!?;:])\s*'),
          (match) => '${match.group(1)!} ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (out.isNotEmpty && !RegExp(r'[.!?]$').hasMatch(out)) {
      out = '$out.';
    }

    return out;
  }
}
