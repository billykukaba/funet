import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';

/// Registered specialized agent identifiers (Bible Tome 5 engines).
enum JarvisAgentId {
  creator,
  socialKnowledge,
  fusion,
  vision,
  chat,
  discover,
}

extension JarvisAgentIdCode on JarvisAgentId {
  String get code {
    switch (this) {
      case JarvisAgentId.creator:
        return 'CREATOR_ENGINE';
      case JarvisAgentId.socialKnowledge:
        return 'SOCIAL_KNOWLEDGE_ENGINE';
      case JarvisAgentId.fusion:
        return 'FUSION_ENGINE';
      case JarvisAgentId.vision:
        return 'VISION_ENGINE';
      case JarvisAgentId.chat:
        return 'CHAT_ENGINE';
      case JarvisAgentId.discover:
        return 'DISCOVER_ENGINE';
    }
  }

  String get displayName {
    switch (this) {
      case JarvisAgentId.creator:
        return 'Creator Engine';
      case JarvisAgentId.socialKnowledge:
        return 'Social Knowledge Engine';
      case JarvisAgentId.fusion:
        return 'Fusion Engine';
      case JarvisAgentId.vision:
        return 'Vision Engine';
      case JarvisAgentId.chat:
        return 'Chat Engine';
      case JarvisAgentId.discover:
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
  final JarvisAgentId? agentId;
  final String message;

  /// True when the agent accepted the task but full execution is not wired yet.
  final bool prepared;
  final bool denied;

  /// Optional sub-handler id (e.g. content_assistant, content_analyzer).
  final String? handler;

  factory AgentResult.selected({
    required JarvisAgentId agentId,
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
abstract class JarvisSpecializedAgent {
  JarvisAgentId get id;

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
