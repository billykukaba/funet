import 'package:funet/omni/agents/agent_contract.dart';
import 'package:funet/omni/agents/chat/chat_engine.dart';
import 'package:funet/omni/agents/creator/creator_engine.dart';
import 'package:funet/omni/agents/discover/discover_engine.dart';
import 'package:funet/omni/agents/fusion/fusion_engine.dart';
import 'package:funet/omni/agents/social/social_knowledge_engine.dart';
import 'package:funet/omni/agents/vision/vision_engine.dart';

/// Registry of specialized agents — register more over time without Core changes.
class AgentRegistry {
  AgentRegistry({Map<OmniAgentId, OmniSpecializedAgent>? seed})
      : _agents = Map<OmniAgentId, OmniSpecializedAgent>.from(
          seed ?? defaultAgents(),
        );

  final Map<OmniAgentId, OmniSpecializedAgent> _agents;

  static Map<OmniAgentId, OmniSpecializedAgent> defaultAgents() {
    return {
      OmniAgentId.creator: CreatorEngine(),
      OmniAgentId.socialKnowledge: SocialKnowledgeEngine(),
      OmniAgentId.fusion: FusionEngine(),
      OmniAgentId.vision: VisionEngine(),
      OmniAgentId.chat: ChatEngine(),
      OmniAgentId.discover: DiscoverEngine(),
    };
  }

  OmniSpecializedAgent? get(OmniAgentId id) => _agents[id];

  OmniSpecializedAgent? byCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final agent in _agents.values) {
      if (agent.code == normalized) return agent;
    }
    return null;
  }

  void register(OmniSpecializedAgent agent) {
    _agents[agent.id] = agent;
  }

  bool contains(OmniAgentId id) => _agents.containsKey(id);

  List<OmniSpecializedAgent> get all =>
      List.unmodifiable(_agents.values);
}
