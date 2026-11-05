import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/chat/chat_core_client.dart';
import 'package:funet/jarvis/agents/chat/chat_session_context.dart';
import 'package:funet/jarvis/agents/chat/chat_session_ops.dart';

export 'chat_core_client.dart';
export 'chat_session_context.dart';
export 'chat_session_ops.dart';

/// Optional hooks to FUNET Chat UI — no-op by default (Phase 2 wires live).
abstract class ChatFunetBridge {
  void openChatTab();
  void openConversation({String? contactName, String? conversationId});
  void openInvitations();
  void openStatusViewer({String? statusId});
}

abstract final class ChatBridgeHost {
  static ChatFunetBridge? live;
}

class NoopChatFunetBridge implements ChatFunetBridge {
  @override
  void openChatTab() {}

  @override
  void openConversation({String? contactName, String? conversationId}) {}

  @override
  void openInvitations() {}

  @override
  void openStatusViewer({String? statusId}) {}
}

/// Chat Engine — façade d'orchestration Chat (Phase 1 = Core bridge + contracts).
///
/// Intelligence lives in JARVIS Core `chat_action`. This class does not reason.
/// Pas de ChatSuperAgent.
class ChatEngine extends JarvisSpecializedAgent {
  ChatEngine({
    ChatFunetBridge? funetBridge,
    ChatSessionOps? sessionOps,
    ChatCoreClient? coreClient,
    bool preferCore = true,
  })  : _bridge = funetBridge ?? NoopChatFunetBridge(),
        _sessionOps = sessionOps,
        _coreClient = coreClient ?? const ChatCoreClient(),
        _preferCore = preferCore;

  final ChatFunetBridge _bridge;
  final ChatSessionOps? _sessionOps;
  final ChatCoreClient _coreClient;
  final bool _preferCore;

  ChatFunetBridge get _effectiveBridge => ChatBridgeHost.live ?? _bridge;

  ChatSessionOps? get _ops => _sessionOps ?? ChatSessionOpsHost.live;

  ChatCoreClient get coreClient => _coreClient;

  static const String handlerEngine = 'chat_engine';
  static const String handlerCore = 'chat_core_bridge';
  static const String handlerSession = 'chat_session_ops';

  @override
  JarvisAgentId get id => JarvisAgentId.chat;

  /// Remote orchestration (same Intent path as voice/text). Returns null offline.
  Future<Map<String, dynamic>?> orchestrateRemote({
    required String text,
    required String userId,
    ChatSessionContext? context,
    bool execute = false,
    String? lastContact,
  }) async {
    if (!_preferCore) return null;
    return _coreClient.orchestrate(
      text: text,
      userId: userId,
      context: context,
      execute: execute,
      lastContact: lastContact,
    );
  }

  Future<Map<String, dynamic>?> planRemote({
    required String text,
    required String userId,
    ChatSessionContext? context,
  }) {
    return _coreClient.plan(
      text: text,
      userId: userId,
      context: context,
    );
  }

  void openChat() => _effectiveBridge.openChatTab();

  void openConversation({String? contactName, String? conversationId}) {
    _effectiveBridge.openConversation(
      contactName: contactName,
      conversationId: conversationId,
    );
  }

  ChatSessionOps? get sessionOps => _ops;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    request.contextManager?.observe(request.text);

    if (_preferCore) {
      final remote = await orchestrateRemote(
        text: request.text,
        userId: 'local',
        execute: false,
      );
      if (remote != null && remote['status'] != 'FAILED') {
        return AgentResult.selected(
          agentId: id,
          message: (remote['message'] as String?) ??
              'Plan Chat reçu depuis JARVIS Core.',
          handler: handlerCore,
          prepared: remote['plan'] != null,
        );
      }
    }

    // Offline / Core down — Phase 1 returns prepared plan stub only.
    return AgentResult.selected(
      agentId: id,
      message:
          'Chat Engine prêt (Phase 1). Orchestration locale différée — '
          'JARVIS Core chat_action indisponible.',
      handler: handlerEngine,
      prepared: true,
    );
  }
}
