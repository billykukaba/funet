import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/funet_jarvis_runtime.dart';
import 'package:funet/core/jarvis/jarvis_action_executor.dart';
import 'package:funet/core/jarvis/jarvis_api_client.dart';
import 'package:funet/core/jarvis/jarvis_awareness_service.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/jarvis/jarvis_publication_assistant.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/voice/jarvis_conversation_handler.dart';
import 'package:funet/core/voice/jarvis_voice_session_phase.dart';
import 'package:funet/core/voice/jarvis_voice_state.dart';
import 'package:funet/core/voice/speech_to_text_service.dart';
import 'package:funet/core/voice/text_to_speech_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Continuous voice mode wired to Jarvis Core Intelligence + Awareness.
///
/// Cloud path goes through [JarvisClient] (public Integration API).
/// Local helpers (awareness / offline SDK) remain adapters only.
class RealtimeConversationEngine {
  RealtimeConversationEngine({
    SpeechToTextService? speechToText,
    TextToSpeechService? textToSpeech,
    JarvisClient? jarvisClient,
    @Deprecated('Use jarvisClient') JarvisApiClient? jarvisApiClient,
    JarvisVoiceState? voiceState,
  })  : _speechToText = speechToText,
        _textToSpeech = textToSpeech,
        _jarvisClient = jarvisClient ??
            JarvisClient(api: jarvisApiClient ?? const JarvisApiClient()),
        state = voiceState ?? JarvisVoiceState();

  final SpeechToTextService? _speechToText;
  final TextToSpeechService? _textToSpeech;
  final JarvisClient _jarvisClient;
  final JarvisVoiceState state;
  final JarvisVoiceSessionController _session = JarvisVoiceSessionController();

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

  /// True while permanent listening loop is armed / running.
  bool get isSessionActive =>
      _permanentMode && !state.userPausedListening;

  /// TTS only — safe for post-UI bootstrap (no microphone).
  Future<void> warmUpLight() async {
    if (_warmedUpLight) return;
    try {
      await textToSpeech.warmUp().timeout(_speechInitTimeout);
      _warmedUpLight = true;
    } catch (error) {
      VoicePipelineLog.jarvisError(error);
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

    VoicePipelineLog.jarvisMicInit();
    try {
      await warmUpLight();

      final ready = await _speechToTextService
          .initialize()
          .timeout(_speechInitTimeout, onTimeout: () => false);

      if (!ready || _speechToTextService.permissionDenied) {
        state.setMicReady(false);
        _transition(JarvisVoiceSessionPhase.idle);
        if (context.mounted) {
          _showPermissionDenied(context);
        }
        return;
      }

      state.setMicReady(true);
      VoicePipelineLog.jarvisMicReady();
      await _ensureLoop();
    } catch (error) {
      VoicePipelineLog.jarvisError('startPermanentListening: $error');
      state.setMicReady(false);
      _transition(JarvisVoiceSessionPhase.idle);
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

      if (!state.isJarvisMicReady) {
        final ready = await _speechToTextService
            .initialize()
            .timeout(_speechInitTimeout, onTimeout: () => false);
        if (!ready) {
          if (context.mounted) _showPermissionDenied(context);
          return;
        }
        state.setMicReady(true);
        VoicePipelineLog.jarvisMicReady();
      }

      _permanentMode = true;
      await _ensureLoop();
    } catch (error) {
      VoicePipelineLog.jarvisError('handleVoiceCommand: $error');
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
    _transition(JarvisVoiceSessionPhase.idle);
    await _speechToTextService.stop();
  }

  Future<void> stopListening() async {
    state.setUserPaused(true);
    _transition(JarvisVoiceSessionPhase.idle);
    await _speechToTextService.stop();
    if (!textToSpeech.isSpeaking) {
      await textToSpeech.stop();
    }
  }

  void _transition(JarvisVoiceSessionPhase phase) {
    if (!_session.trySet(phase)) return;
    state.setSessionPhase(phase);
  }

  Future<void> _ensureLoop() async {
    if (_loopRunning || !_permanentMode || state.userPausedListening) return;
    if (!state.isJarvisMicReady) return;
    _loopRunning = true;
    unawaited(_runPermanentLoop());
  }

  Future<void> _scheduleRestart() async {
    if (!_session.markRestartScheduled()) return;
    if (state.userPausedListening || !_permanentMode) {
      _session.clearRestartScheduled();
      return;
    }

    _transition(JarvisVoiceSessionPhase.restarting);
    VoicePipelineLog.jarvisListeningStoppedUnexpectedly();
    await Future<void>.delayed(_restartDelay);
    _session.clearRestartScheduled();

    if (state.userPausedListening || !_permanentMode) {
      _transition(JarvisVoiceSessionPhase.idle);
      return;
    }

    VoicePipelineLog.jarvisListeningRestarted();
    _transition(JarvisVoiceSessionPhase.idle);
  }

  Future<void> _runPermanentLoop() async {
    try {
      while (_permanentMode &&
          !state.userPausedListening &&
          state.isJarvisMicReady) {
        if (_session.phase == JarvisVoiceSessionPhase.speaking ||
            _session.phase == JarvisVoiceSessionPhase.processing ||
            textToSpeech.isSpeaking) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          continue;
        }

        if (_speechToTextService.isListening) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          continue;
        }

        _transition(JarvisVoiceSessionPhase.listening);
        VoicePipelineLog.jarvisListeningStarted();

        final result = await _speechToTextService.listenForUtterance(
          silenceAfterSpeech: const Duration(milliseconds: 1000),
          listenFor: const Duration(seconds: 45),
          shouldContinue: () =>
              _permanentMode &&
              !state.userPausedListening &&
              _session.phase != JarvisVoiceSessionPhase.speaking &&
              _session.phase != JarvisVoiceSessionPhase.processing,
          onSpeechDetected: () {
            if (textToSpeech.isSpeaking) {
              unawaited(textToSpeech.stop());
            }
          },
        );

        if (!_permanentMode || state.userPausedListening) break;

        if (result.permissionDenied) {
          state.setMicReady(false);
          _transition(JarvisVoiceSessionPhase.idle);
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
          _transition(JarvisVoiceSessionPhase.idle);
          break;
        }

        if (result.hasText) {
          final ctx = _rootContext;
          if (ctx == null || !ctx.mounted) break;
          await _handleUtterance(ctx, result.text!.trim());
          VoicePipelineLog.jarvisListeningResumed();
          await Future<void>.delayed(_restartDelay);
          continue;
        }

        if (result.sessionEnd == ListenSessionEnd.error ||
            result.endedUnexpectedly) {
          await _scheduleRestart();
          continue;
        }

        if (result.shouldRestart) {
          _transition(JarvisVoiceSessionPhase.restarting);
          await Future<void>.delayed(_restartDelay);
          _transition(JarvisVoiceSessionPhase.idle);
          continue;
        }

        _transition(JarvisVoiceSessionPhase.idle);
        await Future<void>.delayed(_restartDelay);
      }
    } finally {
      _loopRunning = false;
      if (_permanentMode &&
          !state.userPausedListening &&
          state.isJarvisMicReady &&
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
    VoicePipelineLog.jarvisProcessingStart();
    state.setProcessing(true);
    _transition(JarvisVoiceSessionPhase.processing);
    await _speechToTextService.stop();

    try {
      // Session control FIRST — stop listening must not depend on Core.
      final sessionControl =
          JarvisConversationHandler.tryStopListening(trimmed);
      if (sessionControl != null) {
        state.setUserPaused(true);
        _transition(JarvisVoiceSessionPhase.idle);
        await _speak(sessionControl.message);
        return;
      }

      // Suite d’une explication publication (importance → Memory HITL, pas d’auto-save).
      final importance =
          JarvisPublicationAssistant.tryImportanceReply(trimmed);
      if (importance != null) {
        await _speak(importance);
        return;
      }

      // Host HITL only — confirm/reject a pending proposal before Core.
      // Not a second brain: product ContextEngine filter for open proposals.
      if (state.pendingProposal != null) {
        final hitl = JarvisAwarenessService.tryAnswer(
          trimmed,
          pendingProposal: state.pendingProposal,
        );
        if (hitl != null &&
            (hitl.isExecutableCommand ||
                hitl.action == JarvisActions.conversation)) {
          if (hitl.action == JarvisActions.proposeOpen) {
            state.setPendingProposal({
              'confirm_action': hitl.payload.containsKey('liveId')
                  ? JarvisActions.openLive
                  : JarvisActions.openContent,
              'confirm_message': 'Très bien, je l\'ouvre.',
              'payload': hitl.payload,
            });
          } else if (hitl.isExecutableCommand) {
            state.setPendingProposal(null);
            if (context.mounted) {
              await JarvisActionExecutor.execute(context, hitl);
            }
          } else {
            state.setPendingProposal(null);
          }
          await _speak(hitl.message);
          return;
        }
      }

      // Envoi messagerie explicite — prioritaire (Chat + toute l’app).
      final earlySend = JarvisAwarenessService.tryAnswer(
        trimmed,
        pendingProposal: null,
      );
      if (earlySend != null &&
          earlySend.action == JarvisActions.sendMessage &&
          context.mounted) {
        state.setPendingProposal(null);
        await JarvisActionExecutor.execute(context, earlySend);
        final speak = JarvisActionExecutor.lastSendSpeakMessage ??
            earlySend.message;
        await _speak(speak);
        return;
      }

      // Official unique local path: Jarvis Core → Unified Intelligence → Gateway.
      if (!context.mounted) return;
      final runtime = FunetJarvisRuntime.instance;
      final localCore = await runtime.tryLocalInteract(
        trimmed,
        context: context,
        dispatchPreparedAction: true,
      );
      if (localCore != null) {
        state.setPendingProposal(null);
        final mapped = runtime.toCommandResponse(localCore);
        // Gateway already dispatched navigation; avoid double-open via executor.
        if (mapped.isExecutableCommand &&
            localCore.actionResult == null &&
            context.mounted) {
          await JarvisActionExecutor.execute(context, mapped);
        }
        final speak = mapped.action == JarvisActions.sendMessage
            ? (JarvisActionExecutor.lastSendSpeakMessage ?? mapped.message)
            : mapped.message;
        await _speak(speak);
        return;
      }

      // Host context Q&A (où suis-je, messages non lus…) before cloud.
      final contextAnswer = JarvisAwarenessService.tryAnswer(
        trimmed,
        pendingProposal: null,
      );
      if (contextAnswer != null) {
        if (contextAnswer.action == JarvisActions.proposeOpen) {
          state.setPendingProposal({
            'confirm_action': contextAnswer.payload.containsKey('liveId')
                ? JarvisActions.openLive
                : JarvisActions.openContent,
            'confirm_message': 'Très bien, je l\'ouvre.',
            'payload': contextAnswer.payload,
          });
        } else if (contextAnswer.isExecutableCommand) {
          state.setPendingProposal(null);
          if (context.mounted) {
            await JarvisActionExecutor.execute(context, contextAnswer);
          }
        } else {
          state.setPendingProposal(null);
        }
        final speak = contextAnswer.action == JarvisActions.sendMessage
            ? (JarvisActionExecutor.lastSendSpeakMessage ??
                contextAnswer.message)
            : contextAnswer.message;
        await _speak(speak);
        return;
      }

      var response = await _jarvisClient.sendCommand(
        userId: MockData.currentUser.id,
        text: trimmed,
      );

      if (!response.success && response.action == JarvisActions.unknown) {
        if (!context.mounted) return;
        final contextPayload = _buildContext(context);
        // Voice First Runtime (Core) — turn with session + directives.
        response = await _jarvisClient.sendVoiceUtterance(
          userId: MockData.currentUser.id,
          text: trimmed,
          context: contextPayload,
        );
      }

      if (!context.mounted) return;

      if (!response.success && response.action == JarvisActions.unknown) {
        final fallback = JarvisAwarenessService.tryAnswer(
          trimmed,
          pendingProposal: state.pendingProposal,
        );
        if (fallback != null) {
          response = fallback;
        }
      }

      if (response.action == JarvisActions.proposeOpen) {
        state.setPendingProposal({
          'confirm_action': response.payload.containsKey('liveId')
              ? JarvisActions.openLive
              : JarvisActions.openContent,
          'confirm_message': 'Très bien, je l\'ouvre.',
          'payload': response.payload,
        });
        await _speak(response.message);
        return;
      }

      state.setPendingProposal(null);

      if (response.isExecutableCommand && context.mounted) {
        await JarvisActionExecutor.execute(context, response);
      }

      final speak = response.action == JarvisActions.sendMessage
          ? (JarvisActionExecutor.lastSendSpeakMessage ?? response.message)
          : response.message;
      await _speak(speak);
    } catch (error) {
      VoicePipelineLog.jarvisError('_handleUtterance: $error');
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
    _transition(JarvisVoiceSessionPhase.speaking);
    state.setSpeaking(true);
    VoicePipelineLog.ttsStarted();
    try {
      await textToSpeech.speakAndWait(message);
    } finally {
      state.setSpeaking(false);
      VoicePipelineLog.ttsFinished();
      if (!state.userPausedListening && _permanentMode) {
        _transition(JarvisVoiceSessionPhase.idle);
      } else {
        _transition(JarvisVoiceSessionPhase.idle);
      }
    }
  }

  void _showPermissionDenied(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Autorise le microphone dans ton navigateur pour parler à Jarvis.',
        ),
        duration: Duration(seconds: 6),
      ),
    );
    unawaited(
      textToSpeech.speakAndWait(
        'Autorise le micro dans Chrome pour parler à Jarvis.',
      ),
    );
  }

  @Deprecated('Use handleVoiceCommand')
  Future<void> toggleContinuousListening(BuildContext context) =>
      handleVoiceCommand(context);
}
