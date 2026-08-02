import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/conversation/conversation_state.dart';
import 'package:funet/jarvis/conversation/dialogue_manager.dart';
import 'package:funet/jarvis/conversation/interruption_manager.dart';
import 'package:funet/jarvis/conversation/session_manager.dart';
import 'package:funet/jarvis/intelligence/intelligence_layer.dart';
import 'package:funet/jarvis/intelligence/intention_analyzer.dart';
import 'package:funet/jarvis/intelligence/response_strategy.dart';

/// One continuous-conversation turn result.
class ConversationTurnResult {
  const ConversationTurnResult({
    required this.userText,
    required this.assistantMessage,
    required this.dialogue,
    this.intelligence,
    this.interrupted = false,
    this.sessionId,
  });

  final String userText;
  final String assistantMessage;
  final DialogueTurn dialogue;
  final IntelligenceResult? intelligence;
  final bool interrupted;
  final String? sessionId;
}

/// Continuous conversation coordinator for the Jarvis foundation.
///
/// Distinct from `lib/core/voice/RealtimeConversationEngine` (UI product loop).
/// This engine wires Session → Dialogue → Intelligence → interruptible TTS.
class JarvisRealtimeConversationEngine {
  JarvisRealtimeConversationEngine({
    SessionManager? sessionManager,
    DialogueManager? dialogueManager,
    InterruptionManager? interruptionManager,
    IntelligenceLayer? intelligenceLayer,
    FunetNavigationBridge? navigationBridge,
  })  : _sessions = sessionManager ?? SessionManager(),
        _dialogue = dialogueManager ?? DialogueManager(),
        _interruptions = interruptionManager ?? InterruptionManager(),
        _intelligence = intelligenceLayer ??
            IntelligenceLayer(navigationBridge: navigationBridge);

  final SessionManager _sessions;
  final DialogueManager _dialogue;
  final InterruptionManager _interruptions;
  final IntelligenceLayer _intelligence;

  SessionManager get sessions => _sessions;
  DialogueManager get dialogueManager => _dialogue;
  InterruptionManager get interruptions => _interruptions;
  IntelligenceLayer get intelligence => _intelligence;
  ConversationState get state => _sessions.state;
  bool get isSpeaking => _interruptions.isSpeaking;

  /// Opens an ephemeral conversation session.
  String startSession({String? sessionId}) =>
      _sessions.start(sessionId: sessionId);

  /// Clears temporary state and closes the session.
  void endSession() {
    _interruptions.playback.stop();
    _sessions.end();
  }

  /// Process one user utterance in the continuous dialogue.
  Future<ConversationTurnResult> handleUtterance(
    String utterance, {
    bool speak = true,
  }) async {
    _sessions.ensureActive();
    final turn = _dialogue.interpret(utterance, _sessions.state);

    if (turn.isStop) {
      final stop = await _interruptions.handleStop();
      return ConversationTurnResult(
        userText: utterance,
        assistantMessage: stop.message,
        dialogue: turn,
        interrupted: true,
        sessionId: _sessions.sessionId,
      );
    }

    // Barge-in: if user speaks while Jarvis talks, stop first.
    if (_interruptions.isSpeaking) {
      await _interruptions.handleStop();
    }

    _dialogue.updateStateAfterTurn(turn, _sessions.state);
    _sessions.touch();

    // Follow-up message to friend — keep context, don't lose entity.
    if (turn.resolvedAction == 'find_friend') {
      final message =
          'Je prépare la recherche de votre ami. Dites-moi quand envoyer un message.';
      _sessions.state.lastAssistantMessage = message;
      if (speak) await _interruptions.speak(message);
      return ConversationTurnResult(
        userText: utterance,
        assistantMessage: message,
        dialogue: turn,
        sessionId: _sessions.sessionId,
      );
    }

    if (turn.resolvedAction == 'send_message' && turn.resolvedEntity != null) {
      final message =
          'D\'accord, j\'ouvre l\'envoi d\'un message à ${turn.resolvedEntity}.';
      _sessions.state.lastAssistantMessage = message;
      _sessions.state.lastAction = 'send_message';
      if (speak) await _interruptions.speak(message);
      return ConversationTurnResult(
        userText: utterance,
        assistantMessage: message,
        dialogue: turn,
        sessionId: _sessions.sessionId,
      );
    }

    final textForIntelligence = turn.isCorrection
        ? utterance
        : (turn.expandedText ?? utterance);

    final intel = await _intelligence.process(
      textForIntelligence,
      detail: ResponseDetail.short,
    );

    _sessions.state.lastAssistantMessage = intel.message;
    if (intel.actionResult?.targetPage != null) {
      _sessions.state.lastAction = 'open_${intel.actionResult!.targetPage}';
    }

    // Sync Context Manager via intelligence layer already observed.

    if (speak && intel.message.isNotEmpty) {
      await _interruptions.speak(intel.message);
    }

    return ConversationTurnResult(
      userText: utterance,
      assistantMessage: intel.message,
      dialogue: turn,
      intelligence: intel,
      sessionId: _sessions.sessionId,
    );
  }

  /// Explicit stop (UI button or voice « Stop »).
  Future<InterruptionResult> stopSpeaking() => _interruptions.handleStop();
}
