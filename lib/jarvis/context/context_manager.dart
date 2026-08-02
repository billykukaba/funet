import 'package:funet/jarvis/context/context_analyzer.dart';
import 'package:funet/jarvis/context/conversation_context.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Understands the current situation for Jarvis Core / Action Engine.
///
/// Tracks: current user, conversation, previous action, request goal.
class ContextManager {
  ContextManager({
    MemoryManager? memoryManager,
    ContextAnalyzer? analyzer,
  })  : _memory = memoryManager,
        _analyzer = analyzer ?? ContextAnalyzer(memoryManager: memoryManager);

  MemoryManager? _memory;
  final ContextAnalyzer _analyzer;

  ConversationContext _conversation = const ConversationContext();
  JarvisContext _context = const JarvisContext();

  ConversationContext get conversation => _conversation;
  JarvisContext get current => _context;
  ContextAnalyzer get analyzer => _analyzer;

  void attachMemory(MemoryManager memory) {
    _memory = memory;
    _analyzer.attachMemory(memory);
  }

  void update(JarvisContext context) {
    _context = context;
  }

  void updateConversation(ConversationContext conversation) {
    _conversation = conversation;
    if (_memory != null) {
      if (conversation.previousAction != null) {
        _memory!.temporaryMemory
            .setLastCommand(conversation.previousAction!);
      }
      if (conversation.previousTarget != null) {
        _memory!.temporaryMemory.setLastTarget(conversation.previousTarget!);
      }
    }
  }

  void merge({
    String? userId,
    String? screenId,
    String? locale,
    String? sessionId,
    Map<String, String>? extras,
  }) {
    _context = _context.copyWith(
      userId: userId,
      screenId: screenId,
      locale: locale,
      sessionId: sessionId,
      extras: extras,
    );
    _conversation = _conversation.copyWith(
      userId: userId ?? _conversation.userId,
      screenId: screenId ?? _conversation.screenId,
      locale: locale ?? _conversation.locale,
      sessionId: sessionId ?? _conversation.sessionId,
    );
  }

  /// Builds context used for a single request (session + request overlay).
  JarvisContext forRequest(JarvisRequest request) {
    return _context.copyWith(
      userId: request.context.userId ?? _context.userId,
      screenId: request.context.screenId ?? _context.screenId,
      locale: request.context.locale,
      sessionId: request.context.sessionId ?? _context.sessionId,
      extras: {
        ..._context.extras,
        ...request.context.extras,
      },
    );
  }

  /// Observes an utterance, updates conversation + temporary memory.
  ResolvedUtterance observe(String utterance) {
    final resolved = _analyzer.analyze(
      utterance,
      conversation: _conversation,
    );

    var next = _conversation.copyWith(lastUtterance: utterance);

    if (resolved.resolvedGoal == 'open_chat' || resolved.referent == 'chat') {
      next = next.copyWith(
        previousAction: 'OPEN_CHAT',
        previousTarget: 'chat',
        currentGoal: 'open_chat',
      );
      _memory?.rememberCommand(commandCode: 'OPEN_CHAT', target: 'chat');
    } else if (resolved.resolvedGoal == 'open_profile' ||
        resolved.referent == 'profile') {
      next = next.copyWith(
        previousAction: 'OPEN_PROFILE',
        previousTarget: 'profile',
        currentGoal: 'open_profile',
      );
      _memory?.rememberCommand(commandCode: 'OPEN_PROFILE', target: 'profile');
    } else if (resolved.resolvedGoal != null) {
      next = next.copyWith(currentGoal: resolved.resolvedGoal);
    }

    _conversation = next;
    return resolved;
  }

  /// Resolves follow-ups using temporary / conversation memory.
  ResolvedUtterance resolve(String utterance) {
    return _analyzer.analyze(utterance, conversation: _conversation);
  }

  void setPreviousAction({
    required String action,
    required String target,
  }) {
    _conversation = _conversation.copyWith(
      previousAction: action,
      previousTarget: target,
    );
    _memory?.rememberCommand(commandCode: action, target: target);
  }

  void clearSession() {
    _context = const JarvisContext();
    _conversation = const ConversationContext();
    _memory?.clearTemporary();
  }
}
