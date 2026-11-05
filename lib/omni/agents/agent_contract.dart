import 'package:funet/omni/context/context_manager.dart';
import 'package:funet/omni/memory/memory_manager.dart';

/// Registered specialized agent identifiers (Bible Tome 5 engines).
enum OmniAgentId {
  creator,
  socialKnowledge,
  fusion,
  vision,
  chat,
  discover,
}

extension OmniAgentIdCode on OmniAgentId {
  String get code {
    switch (this) {
      case OmniAgentId.creator:
        return 'CREATOR_ENGINE';
      case OmniAgentId.socialKnowledge:
        return 'SOCIAL_KNOWLEDGE_ENGINE';
      case OmniAgentId.fusion:
        return 'FUSION_ENGINE';
      case OmniAgentId.vision:
        return 'VISION_ENGINE';
      case OmniAgentId.chat:
        return 'CHAT_ENGINE';
      case OmniAgentId.discover:
        return 'DISCOVER_ENGINE';
    }
  }

  String get displayName {
    switch (this) {
      case OmniAgentId.creator:
        return 'Creator Engine';
      case OmniAgentId.socialKnowledge:
        return 'Social Knowledge Engine';
      case OmniAgentId.fusion:
        return 'Fusion Engine';
      case OmniAgentId.vision:
        return 'Vision Engine';
      case OmniAgentId.chat:
        return 'Chat Engine';
      case OmniAgentId.discover:
        return 'Discover Engine';
    }
  }
}

/// Request passed to a specialized agent.
class AgentRequest {
  const AgentRequest({
    required this.text,
    this.contextManager,
    this.memoryManager,
    this.allowUserMemory = false,
  });

  final String text;
  final ContextManager? contextManager;
  final MemoryManager? memoryManager;

  /// Must be true **and** MemoryPermission granted to read user prefs.
  final bool allowUserMemory;
}

/// Public-safe result from an agent (or orchestrator denial).
class AgentResult {
  const AgentResult({
    required this.success,
    required this.agentId,
    required this.message,
    this.prepared = true,
    this.denied = false,
    this.handler,
  });

  final bool success;
  final OmniAgentId? agentId;
  final String message;

  /// True when the agent accepted the task but full execution is not wired yet.
  final bool prepared;
  final bool denied;

  /// Optional sub-handler id (e.g. content_assistant, content_analyzer).
  final String? handler;

  factory AgentResult.selected({
    required OmniAgentId agentId,
    required String message,
    bool prepared = true,
    String? handler,
  }) {
    return AgentResult(
      success: true,
      agentId: agentId,
      message: message,
      prepared: prepared,
      handler: handler,
    );
  }

  factory AgentResult.denied(String message) {
    return AgentResult(
      success: false,
      agentId: null,
      message: message,
      prepared: false,
      denied: true,
    );
  }

  factory AgentResult.unrouted(String message) {
    return AgentResult(
      success: false,
      agentId: null,
      message: message,
      prepared: false,
    );
  }
}

/// Contract for specialized engines — implement gradually.
abstract class OmniSpecializedAgent {
  OmniAgentId get id;

  String get code => id.code;

  /// May use context; user memory only if [AgentRequest.allowUserMemory]
  /// and [MemoryPermission] allows.
  Future<AgentResult> handle(AgentRequest request);

  /// Helper: read an authorized session preference, or null.
  String? readAuthorizedPreference(AgentRequest request, String key) {
    if (!request.allowUserMemory) return null;
    final memory = request.memoryManager;
    if (memory == null) return null;
    if (!memory.permission.isKeyGranted(key) &&
        memory.userMemory.get(key) == null) {
      return null;
    }
    return memory.userMemory.get(key);
  }
}
