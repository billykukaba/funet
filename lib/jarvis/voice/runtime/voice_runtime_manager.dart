import 'dart:async';

import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/conversation/conversation.dart';
import 'package:funet/jarvis/core/jarvis_core.dart';
import 'package:funet/jarvis/integrations/azure/azure_speech_config.dart';
import 'package:funet/jarvis/voice/runtime/audio_session_manager.dart';
import 'package:funet/jarvis/voice/runtime/microphone_manager.dart';
import 'package:funet/jarvis/voice/runtime/voice_state_manager.dart';
import 'package:funet/jarvis/voice/voice_engine.dart';

/// Prepared wake-word hook (no ML in this phase).
abstract class WakeWordController {
  bool get isArmed;
  void arm();
  void disarm();
}

class StubWakeWordController implements WakeWordController {
  bool _armed = false;

  @override
  bool get isArmed => _armed;

  @override
  void arm() => _armed = true;

  @override
  void disarm() => _armed = false;
}

class VoiceRuntimeStartResult {
  const VoiceRuntimeStartResult({
    required this.success,
    required this.sessionId,
    this.message = '',
    this.errorCode,
  });

  final bool success;
  final String? sessionId;
  final String message;
  final String? errorCode;
}

/// Orchestrates foundation voice stack:
/// Wake Word · VoiceEngine · STT/TTS · Realtime Conversation · mic/session.
class VoiceRuntimeManager {
  VoiceRuntimeManager({
    JarvisCore? jarvisCore,
    VoiceEngine? voiceEngine,
    JarvisRealtimeConversationEngine? conversationEngine,
    VoiceStateManager? stateManager,
    MicrophoneManager? microphoneManager,
    AudioSessionManager? audioSessionManager,
    WakeWordController? wakeWord,
    FunetNavigationBridge? navigationBridge,
    AzureSpeechConfig? speechConfig,
  })  : _core = jarvisCore ?? JarvisCore(),
        _state = stateManager ?? VoiceStateManager(),
        _mic = microphoneManager ?? MicrophoneManager(),
        _audio = audioSessionManager ?? AudioSessionManager(),
        _wake = wakeWord ?? StubWakeWordController() {
    _voice = voiceEngine ??
        VoiceEngine(
          jarvisCore: _core,
          speechConfig: speechConfig ??
              const AzureSpeechConfig(key: '', region: '', mockMode: true),
        );
    _conversation = conversationEngine ??
        JarvisRealtimeConversationEngine(
          navigationBridge: navigationBridge,
        );
  }

  final JarvisCore _core;
  late final VoiceEngine _voice;
  late final JarvisRealtimeConversationEngine _conversation;
  final VoiceStateManager _state;
  final MicrophoneManager _mic;
  final AudioSessionManager _audio;
  final WakeWordController _wake;

  bool _disposed = false;
  String? _activeSessionId;

  JarvisCore get jarvisCore => _core;
  VoiceEngine get voiceEngine => _voice;
  JarvisRealtimeConversationEngine get conversation => _conversation;
  VoiceStateManager get state => _state;
  MicrophoneManager get microphone => _mic;
  AudioSessionManager get audioSession => _audio;
  WakeWordController get wakeWord => _wake;
  String? get activeSessionId => _activeSessionId;
  bool get isRunning =>
      _activeSessionId != null && !_state.isStopped && !_disposed;

  /// Initializes all voice components for a session.
  Future<VoiceRuntimeStartResult> startSession({String? sessionId}) async {
    _ensureNotDisposed();

    _state.transitionTo(VoiceRuntimePhase.standby);
    _wake.arm();

    final mic = await _mic.open();
    if (!mic.success) {
      _state.transitionTo(
        VoiceRuntimePhase.error,
        error: mic.errorCode ?? 'mic_open_failed',
      );
      return VoiceRuntimeStartResult(
        success: false,
        sessionId: null,
        errorCode: mic.errorCode,
        message: mic.message,
      );
    }

    await _audio.activate();
    _voice.startListening();
    final id = _conversation.startSession(sessionId: sessionId);
    _activeSessionId = id;
    _state.transitionTo(VoiceRuntimePhase.listening);

    return VoiceRuntimeStartResult(
      success: true,
      sessionId: id,
      message: 'Session vocale prête (écoute).',
    );
  }

  /// Routes an utterance through conversation while updating runtime phases.
  Future<ConversationTurnResult> handleUtterance(
    String utterance, {
    bool speak = true,
  }) async {
    _ensureNotDisposed();
    if (_activeSessionId == null) {
      await startSession();
    }

    _state.transitionTo(VoiceRuntimePhase.processing);
    final result = await _conversation.handleUtterance(
      utterance,
      speak: speak,
    );

    if (result.interrupted) {
      _state.transitionTo(VoiceRuntimePhase.listening);
      return result;
    }

    _state.transitionTo(VoiceRuntimePhase.responding);
    // After response, return to listening if session still active.
    if (_activeSessionId != null && _mic.isOpen) {
      _state.transitionTo(VoiceRuntimePhase.listening);
    } else {
      _state.transitionTo(VoiceRuntimePhase.standby);
    }
    return result;
  }

  /// Microphone loss: inform user + clean recovery attempt.
  Future<MicrophoneRecoveryResult> handleMicrophoneLoss() async {
    _ensureNotDisposed();
    _mic.simulateLoss(enabled: true);
    await _mic.close();
    _voice.stopListening();
    _state.transitionTo(
      VoiceRuntimePhase.error,
      error: 'microphone_unavailable',
    );

    final recovery = await _mic.recoverFromLoss();
    if (recovery.recovered) {
      _voice.startListening();
      await _audio.resume();
      _state.transitionTo(VoiceRuntimePhase.listening);
    } else {
      _state.transitionTo(
        VoiceRuntimePhase.error,
        error: recovery.errorCode ?? 'recovery_failed',
      );
      _wake.arm(); // back to standby wake readiness when possible
      if (_state.phase == VoiceRuntimePhase.error) {
        _state.transitionTo(VoiceRuntimePhase.standby);
      }
    }
    return recovery;
  }

  /// External audio focus loss (call / other app).
  Future<void> handleAudioInterruption() async {
    await _conversation.stopSpeaking();
    await _audio.notifyInterrupted();
    _voice.stopListening();
    await _mic.close();
    _state.transitionTo(VoiceRuntimePhase.standby);
  }

  Future<void> resumeAfterAudioInterruption() async {
    await _audio.resume();
    final mic = await _mic.open();
    if (mic.success) {
      _voice.startListening();
      _state.transitionTo(VoiceRuntimePhase.listening);
    } else {
      _state.transitionTo(VoiceRuntimePhase.error, error: mic.errorCode);
    }
  }

  /// Ends conversation, closes mic, releases voice resources.
  Future<void> endSession() async {
    if (_disposed) return;

    await _conversation.stopSpeaking();
    _conversation.endSession();
    _voice.stopListening();
    await _mic.close();
    await _audio.deactivate();
    _wake.disarm();
    _activeSessionId = null;
    _state.transitionTo(VoiceRuntimePhase.stopped);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _conversation.endSession();
    _voice.dispose();
    // Prefer [endSession] for awaited teardown; dispose is sync API.
    unawaited(_mic.close());
    unawaited(_audio.deactivate());
    _wake.disarm();
    _activeSessionId = null;
    _state.reset();
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('VoiceRuntimeManager disposed');
    }
  }
}
