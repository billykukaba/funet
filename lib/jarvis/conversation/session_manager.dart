import 'package:funet/jarvis/conversation/conversation_state.dart';

enum ConversationSessionStatus { idle, active, closed }

/// Manages conversation session lifecycle (no permanent storage).
class SessionManager {
  ConversationSessionStatus _status = ConversationSessionStatus.idle;
  String? _sessionId;
  DateTime? _startedAt;
  final ConversationState state = ConversationState();

  ConversationSessionStatus get status => _status;
  String? get sessionId => _sessionId;
  DateTime? get startedAt => _startedAt;
  bool get isActive => _status == ConversationSessionStatus.active;

  /// Creates a new ephemeral session.
  String start({String? sessionId}) {
    _sessionId =
        sessionId ?? 'conv_${DateTime.now().millisecondsSinceEpoch}';
    _startedAt = DateTime.now();
    _status = ConversationSessionStatus.active;
    state.clear();
    return _sessionId!;
  }

  void touch() {
    if (_status == ConversationSessionStatus.active) {
      state.turnCount += 1;
    }
  }

  /// Ends session and clears temporary conversation state.
  void end() {
    _status = ConversationSessionStatus.closed;
    state.clear();
    _sessionId = null;
  }

  void ensureActive() {
    if (!isActive) start();
  }
}
