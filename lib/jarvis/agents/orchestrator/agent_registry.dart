import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/chat/chat_engine.dart';
import 'package:funet/jarvis/agents/creator/creator_engine.dart';
import 'package:funet/jarvis/agents/discover/discover_engine.dart';
import 'package:funet/jarvis/agents/fusion/fusion_engine.dart';
import 'package:funet/jarvis/agents/social/social_knowledge_engine.dart';
import 'package:funet/jarvis/agents/vision/vision_engine.dart';

/// Registry of specialized agents — register more over time without Core changes.
class AgentRegistry {
  AgentRegistry({Map<JarvisAgentId, JarvisSpecializedAgent>? seed})
      : _agents = Map<JarvisAgentId, JarvisSpecializedAgent>.from(
          seed ?? defaultAgents(),
        );

  final Map<JarvisAgentId, JarvisSpecializedAgent> _agents;

  static Map<JarvisAgentId, JarvisSpecializedAgent> defaultAgents() {
    return {
      JarvisAgentId.creator: CreatorEngine(),
      JarvisAgentId.socialKnowledge: SocialKnowledgeEngine(),
      JarvisAgentId.fusion: FusionEngine(),
      JarvisAgentId.vision: VisionEngine(),
      JarvisAgentId.chat: ChatEngine(),
      JarvisAgentId.discover: DiscoverEngine(),
    };
  }

  JarvisSpecializedAgent? get(JarvisAgentId id) => _agents[id];

  JarvisSpecializedAgent? byCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final agent in _agents.values) {
      if (agent.code == normalized) return agent;
    }
    return null;
  }

  void register(JarvisSpecializedAgent agent) {
    _agents[agent.id] = agent;
  }

  bool contains(JarvisAgentId id) => _agents.containsKey(id);

  List<JarvisSpecializedAgent> get all =>
      List.unmodifiable(_agents.values);
}
