import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/omni/context_engine.dart';
import 'package:funet/core/omni/omni_action_executor.dart';
import 'package:funet/core/omni/omni_api_client.dart';
import 'package:funet/core/omni/omni_awareness_service.dart';
import 'package:funet/core/omni/omni_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/voice/omni_conversation_handler.dart';
import 'package:funet/core/voice/omni_voice_session_phase.dart';
import 'package:funet/core/voice/omni_voice_state.dart';
import 'package:funet/core/voice/speech_to_text_service.dart';
import 'package:funet/core/voice/text_to_speech_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Continuous voice mode wired to Omni Core Intelligence + Awareness.
class RealtimeConversationEngine {
  RealtimeConversationEngine({
    SpeechToTextService? speechToText,
    TextToSpeechService? textToSpeech,
    OmniApiClient? omniClient,
    OmniVoiceState? voiceState,
  })  : _speechToText = speechToText,
        _textToSpeech = textToSpeech,
        _omniClient = omniClient ?? const OmniApiClient(),
        state = voiceState ?? OmniVoiceState();

  final SpeechToTextService? _speechToText;
  final TextToSpeechService? _textToSpeech;
  final OmniApiClient _omniClient;
  final OmniVoiceState state;
  final OmniVoiceSessionController _session = OmniVoiceSessionController();

  SpeechToTextService? _lazySpeech;
  TextToSpeechService? _lazyTts;

  static const _speechInitTimeout = Duration(seconds: 10);
  static const _restartDelay = Duration(milliseconds: 400);

  SpeechToTextService get _speechToTextService =>
      _speechToText ?? (_lazySpeech ??= SpeechToTextService());

  TextToSpeechService get textToSpeech =>
      _textToSpeech ?? (_lazyTts ??= TextToSpeechService());

  bool _warmedUpLight = false;
  bool _permanentMode = false;
  bool _loopRunning = false;
  bool _handlingUtterance = false;
  bool _micInitStarted = false;
  BuildContext? _rootContext;
  String? _lastProcessedUtterance;
  DateTime? _lastProcessedAt;

  /// TTS only — safe for post-UI bootstrap (no microphone).
  Future<void> warmUpLight() async {
    if (_warmedUpLight) return;
    try {
      await textToSpeech.warmUp().timeout(_speechInitTimeout);
      _warmedUpLight = true;
    } catch (error) {
      VoicePipelineLog.omniError(error);
    }
  }

  Future<void> startPermanentListening(BuildContext context) async {
    _rootContext = context;
    if (_micInitStarted && _permanentMode) {
      if (!state.userPausedListening && !_loopRunning) {
        unawaited(_ensureLoop());
      }
      return;
    }
    _micInitStarted = true;
    _permanentMode = true;
    state.setUserPaused(false);

    VoicePipelineLog.omniMicInit();
    try {
      await warmUpLight();

      final ready = await _speechToTextService
          .initialize()
          .timeout(_speechInitTimeout, onTimeout: () => false);

      if (!ready || _speechToTextService.permissionDenied) {
        state.setMicReady(false);
        _transition(OmniVoiceSessionPhase.idle);
        if (context.mounted) {
          _showPermissionDenied(context);
        }
        return;
      }

      state.setMicReady(true);
      VoicePipelineLog.omniMicReady();
      await _ensureLoop();
    } catch (error) {
      VoicePipelineLog.omniError('startPermanentListening: $error');
      state.setMicReady(false);
      _transition(OmniVoiceSessionPhase.idle);
    }
  }

  /// Mic click — resume listening and ensure the STT loop is running.
  Future<void> handleVoiceCommand(BuildContext context) async {
    _rootContext = context;
    try {
      if (!_micInitStarted) {
        await startPermanentListening(context);
        return;
      }

      if (state.userPausedListening) {
        state.setUserPaused(false);
      }

      if (!state.isOmniMicReady) {
        final ready = await _speechToTextService
            .initialize()
            .timeout(_speechInitTimeout, onTimeout: () => false);
        if (!ready) {
          if (context.mounted) _showPermissionDenied(context);
          return;
        }
        state.setMicReady(true);
        VoicePipelineLog.omniMicReady();
      }

      _permanentMode = true;
      await _ensureLoop();
    } catch (error) {
      VoicePipelineLog.omniError('handleVoiceCommand: $error');
    }
  }

  /// User pause/resume — secondary control only.
  Future<void> togglePause(BuildContext context) async {
    _rootContext = context;
    if (!_micInitStarted) {
      await startPermanentListening(context);
      return;
    }

    if (state.userPausedListening) {
      state.setUserPaused(false);
      await _ensureLoop();
      return;
    }

    state.setUserPaused(true);
    _transition(OmniVoiceSessionPhase.idle);
    await _speechToTextService.stop();
  }

  Future<void> stopListening() async {
    state.setUserPaused(true);
    _transition(OmniVoiceSessionPhase.idle);
    await _speechToTextService.stop();
    if (!textToSpeech.isSpeaking) {
      await textToSpeech.stop();
    }
  }

  void _transition(OmniVoiceSessionPhase phase) {
    if (!_session.trySet(phase)) return;
    state.setSessionPhase(phase);
  }

  Future<void> _ensureLoop() async {
    if (_loopRunning || !_permanentMode || state.userPausedListening) return;
    if (!state.isOmniMicReady) return;
    _loopRunning = true;
    unawaited(_runPermanentLoop());
  }

  Future<void> _scheduleRestart() async {
    if (!_session.markRestartScheduled()) return;
    if (state.userPausedListening || !_permanentMode) {
      _session.clearRestartScheduled();
      return;
    }

    _transition(OmniVoiceSessionPhase.restarting);
    VoicePipelineLog.omniListeningStoppedUnexpectedly();
    await Future<void>.delayed(_restartDelay);
    _session.clearRestartScheduled();

    if (state.userPausedListening || !_permanentMode) {
      _transition(OmniVoiceSessionPhase.idle);
      return;
    }

    VoicePipelineLog.omniListeningRestarted();
    _transition(OmniVoiceSessionPhase.idle);
  }

  Future<void> _runPermanentLoop() async {
    try {
      while (_permanentMode &&
          !state.userPausedListening &&
          state.isOmniMicReady) {
        if (_session.phase == OmniVoiceSessionPhase.speaking ||
            _session.phase == OmniVoiceSessionPhase.processing ||
            textToSpeech.isSpeaking) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          continue;
        }

        if (_speechToTextService.isListening) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          continue;
        }

        _transition(OmniVoiceSessionPhase.listening);
        VoicePipelineLog.omniListeningStarted();

        final result = await _speechToTextService.listenForUtterance(
          silenceAfterSpeech: const Duration(milliseconds: 1000),
          listenFor: const Duration(seconds: 45),
          shouldContinue: () =>
              _permanentMode &&
              !state.userPausedListening &&
              _session.phase != OmniVoiceSessionPhase.speaking &&
              _session.phase != OmniVoiceSessionPhase.processing,
          onSpeechDetected: () {
            if (textToSpeech.isSpeaking) {
              unawaited(textToSpeech.stop());
            }
          },
        );

        if (!_permanentMode || state.userPausedListening) break;

        if (result.permissionDenied) {
          state.setMicReady(false);
          _transition(OmniVoiceSessionPhase.idle);
          final ctx = _rootContext;
          if (ctx != null && ctx.mounted) {
            _showPermissionDenied(ctx);
          }
          break;
        }

        if (result.sessionEnd == ListenSessionEnd.busy) {
          await Future<void>.delayed(_restartDelay);
          continue;
        }

        if (result.sessionEnd == ListenSessionEnd.cancelled) {
          _transition(OmniVoiceSessionPhase.idle);
          break;
        }

        if (result.hasText) {
          final ctx = _rootContext;
          if (ctx == null || !ctx.mounted) break;
          await _handleUtterance(ctx, result.text!.trim());
          VoicePipelineLog.omniListeningResumed();
          await Future<void>.delayed(_restartDelay);
          continue;
        }

        if (result.sessionEnd == ListenSessionEnd.error ||
            result.endedUnexpectedly) {
          await _scheduleRestart();
          continue;
        }

        if (result.shouldRestart) {
          _transition(OmniVoiceSessionPhase.restarting);
          await Future<void>.delayed(_restartDelay);
          _transition(OmniVoiceSessionPhase.idle);
          continue;
        }

        _transition(OmniVoiceSessionPhase.idle);
        await Future<void>.delayed(_restartDelay);
      }
    } finally {
      _loopRunning = false;
      if (_permanentMode &&
          !state.userPausedListening &&
          state.isOmniMicReady &&
          !_handlingUtterance) {
        unawaited(_ensureLoop());
      }
    }
  }

  Map<String, dynamic> _buildContext(BuildContext context) {
    final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 0;
    ContextEngine.instance.updateContext(
      currentTabIndex: tab,
      currentScreen: state.currentScreen != 'home'
          ? state.currentScreen
          : ContextEngine.screenForTab(tab),
    );
    return ContextEngine.instance.getRealtimeState();
  }

  bool _isDuplicate(String text) {
    final now = DateTime.now();
    if (_lastProcessedUtterance == text &&
        _lastProcessedAt != null &&
        now.difference(_lastProcessedAt!) < const Duration(seconds: 4)) {
      return true;
    }
    _lastProcessedUtterance = text;
    _lastProcessedAt = now;
    return false;
  }

  Future<void> _handleUtterance(BuildContext context, String text) async {
    if (_handlingUtterance || _isDuplicate(text)) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      VoicePipelineLog.emptyVoiceText();
      return;
    }

    _handlingUtterance = true;

    state.setLastText(trimmed);
    VoicePipelineLog.voiceText(trimmed);
    VoicePipelineLog.omniProcessingStart();
    state.setProcessing(true);
    _transition(OmniVoiceSessionPhase.processing);
    await _speechToTextService.stop();

    try {
      final contextAnswer = OmniAwarenessService.tryAnswer(
        trimmed,
        pendingProposal: state.pendingProposal,
      );
      if (contextAnswer != null) {
        if (contextAnswer.action == OmniActions.proposeOpen) {
          state.setPendingProposal({
            'confirm_action': contextAnswer.payload.containsKey('liveId')
                ? OmniActions.openLive
                : OmniActions.openContent,
            'confirm_message': 'Très bien, je l\'ouvre.',
            'payload': contextAnswer.payload,
          });
        } else if (contextAnswer.isExecutableCommand) {
          state.setPendingProposal(null);
          if (context.mounted) {
            await OmniActionExecutor.execute(context, contextAnswer);
          }
        } else {
          state.setPendingProposal(null);
        }
        await _speak(contextAnswer.message);
        return;
      }

      final localChat = OmniConversationHandler.tryRespond(trimmed);
      if (localChat != null) {
        if (localChat.stopListening) {
          state.setUserPaused(true);
          _transition(OmniVoiceSessionPhase.idle);
        }
        await _speak(localChat.message);
        return;
      }

      var response = await _omniClient.sendCommand(
        userId: MockData.currentUser.id,
        text: trimmed,
      );

      if (!response.success && response.action == OmniActions.unknown) {
        if (!context.mounted) return;
        final contextPayload = _buildContext(context);
        response = await _omniClient.sendAssistant(
          userId: MockData.currentUser.id,
          text: trimmed,
          context: contextPayload,
        );
      }

      if (!context.mounted) return;

      if (!response.success && response.action == OmniActions.unknown) {
        final fallback = OmniAwarenessService.tryAnswer(
          trimmed,
          pendingProposal: state.pendingProposal,
        );
        if (fallback != null) {
          response = fallback;
        }
      }

      if (response.action == OmniActions.proposeOpen) {
        state.setPendingProposal({
          'confirm_action': response.payload.containsKey('liveId')
              ? OmniActions.openLive
              : OmniActions.openContent,
          'confirm_message': 'Très bien, je l\'ouvre.',
          'payload': response.payload,
        });
        await _speak(response.message);
        return;
      }

      state.setPendingProposal(null);

      if (response.isExecutableCommand && context.mounted) {
        await OmniActionExecutor.execute(context, response);
      }

      await _speak(response.message);
    } catch (error) {
      VoicePipelineLog.omniError('_handleUtterance: $error');
      if (context.mounted) {
        await _speak('Désolé, une erreur s\'est produite. Réessaie.');
      }
    } finally {
      state.setProcessing(false);
      _handlingUtterance = false;
    }
  }

  Future<void> _speak(String message) async {
    await _speechToTextService.stop();
    _transition(OmniVoiceSessionPhase.speaking);
    state.setSpeaking(true, text: message);
    VoicePipelineLog.ttsStarted();
    try {
      await textToSpeech.speakAndWait(message);
    } finally {
      state.setSpeaking(false);
      VoicePipelineLog.ttsFinished();
      if (!state.userPausedListening && _permanentMode) {
        _transition(OmniVoiceSessionPhase.idle);
      } else {
        _transition(OmniVoiceSessionPhase.idle);
      }
    }
  }

  void _showPermissionDenied(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Autorise le microphone dans ton navigateur pour parler à Omni.',
        ),
        duration: Duration(seconds: 6),
      ),
    );
    unawaited(
      textToSpeech.speakAndWait(
        'Autorise le micro dans Chrome pour parler à Omni.',
      ),
    );
  }

  @Deprecated('Use handleVoiceCommand')
  Future<void> toggleContinuousListening(BuildContext context) =>
      handleVoiceCommand(context);
}
