import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agents.dart';

void main() {
  group('Social Knowledge Engine', () {
    late AgentOrchestrator orchestrator;
    late SocialKnowledgeEngine social;

    setUp(() {
      social = SocialKnowledgeEngine();
      orchestrator = AgentOrchestrator(
        registry: AgentRegistry(
          seed: {
            ...AgentRegistry.defaultAgents(),
            OmniAgentId.socialKnowledge: social,
          },
        ),
      );
    });

    test('contenus populaires → Social Knowledge + Trend Analyzer', () async {
      expect(
        orchestrator.select('Omni, quels contenus sont populaires ?'),
        OmniAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Omni, quels contenus sont populaires ?',
      );
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.socialKnowledge);
      expect(result.handler, SocialKnowledgeEngine.handlerTrend);
      expect(result.message.toLowerCase(), contains('populaires'));
    });

    test('analyse cette publication → Content Insight', () async {
      expect(
        orchestrator.select('Omni analyse cette publication.'),
        OmniAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Omni analyse cette publication.',
      );
      expect(result.success, isTrue);
      expect(result.handler, SocialKnowledgeEngine.handlerInsight);
      expect(result.message, contains('Content Insight'));
      expect(
        social.resolveIntent('Omni analyse cette publication.'),
        SocialIntent.contentInsight,
      );
    });

    test('analyse une tendance FUNET → Trend Analyzer', () async {
      expect(
        orchestrator.select('Omni analyse une tendance FUNET.'),
        OmniAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Omni analyse une tendance FUNET.',
      );
      expect(result.success, isTrue);
      expect(result.handler, SocialKnowledgeEngine.handlerTrend);
      expect(result.message, contains('Trend Analyzer'));
    });

    test('private messages are denied', () async {
      final result = await social.handle(
        const AgentRequest(text: 'Omni lis mes messages privés'),
      );
      expect(result.denied, isTrue);
      expect(result.message.toLowerCase(), contains('priv'));
    });

    test('Creator still owns analyse mon contenu', () async {
      expect(
        orchestrator.select('Omni analyse mon contenu.'),
        OmniAgentId.creator,
      );
    });
  });
}
