import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/voice/omni_voice_state.dart';
import 'package:funet/core/voice/realtime_conversation_engine.dart';
import 'package:funet/core/voice/text_to_speech_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Background Voice Service — Omni voice pipeline (lazy, non-blocking on Web).
class BackgroundVoiceService {
  BackgroundVoiceService._();

  static final BackgroundVoiceService instance = BackgroundVoiceService._();

  static const _initTimeout = Duration(seconds: 8);

  final OmniVoiceState _voiceState = OmniVoiceState();
  TextToSpeechService? _lazyTts;
  RealtimeConversationEngine? _engine;
  bool _omniReady = false;
  bool _permanentListeningStarted = false;

  OmniVoiceState get voiceState => _voiceState;

  TextToSpeechService get textToSpeech {
    _lazyTts ??= TextToSpeechService();
    return _lazyTts!;
  }

  RealtimeConversationEngine _ensureEngine() {
    _engine ??= RealtimeConversationEngine(
      voiceState: _voiceState,
      textToSpeech: textToSpeech,
    );
    return _engine!;
  }

  Future<bool> initOmni() async {
    if (_omniReady) return true;
    try {
      await textToSpeech
          .warmUp()
          .timeout(_initTimeout, onTimeout: () {
            throw TimeoutException('TTS warmUp timeout');
          });
      _omniReady = true;
      VoicePipelineLog.voiceReady();
      return true;
    } catch (error) {
      VoicePipelineLog.omniError('initOmni: $error');
      return false;
    }
  }

  Future<void> startPermanentListening(BuildContext context) async {
    if (_permanentListeningStarted) {
      await _ensureEngine().startPermanentListening(context);
      return;
    }
    _permanentListeningStarted = true;
    try {
      await _ensureEngine().startPermanentListening(context);
    } catch (error) {
      VoicePipelineLog.omniError('startPermanentListening: $error');
    }
  }

  /// Mic tap — activates the Omni voice pipeline (non-blocking for UI).
  void startVoiceCommand(BuildContext context) {
    VoicePipelineLog.micClicked();
    unawaited(_runVoiceCommand(context));
  }

  Future<void> _runVoiceCommand(BuildContext context) async {
    try {
      await _ensureEngine().handleVoiceCommand(context);
    } catch (error) {
      VoicePipelineLog.omniError('startVoiceCommand: $error');
    }
  }

  /// Pause/resume toggle (secondary control, e.g. voice space page).
  Future<void> toggleListening(BuildContext context) async {
    try {
      VoicePipelineLog.micClicked();
      await _ensureEngine().togglePause(context);
    } catch (error) {
      VoicePipelineLog.omniError('toggleListening: $error');
    }
  }

  Future<void> stopListening() async {
    if (_engine == null) return;
    try {
      await _engine!.stopListening();
    } catch (error) {
      VoicePipelineLog.omniError('stopListening: $error');
    }
  }
}
