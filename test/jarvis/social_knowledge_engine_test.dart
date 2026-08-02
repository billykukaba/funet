import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agents.dart';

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
            JarvisAgentId.socialKnowledge: social,
          },
        ),
      );
    });

    test('contenus populaires → Social Knowledge + Trend Analyzer', () async {
      expect(
        orchestrator.select('Jarvis, quels contenus sont populaires ?'),
        JarvisAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis, quels contenus sont populaires ?',
      );
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.socialKnowledge);
      expect(result.handler, SocialKnowledgeEngine.handlerTrend);
      expect(result.message.toLowerCase(), contains('populaires'));
    });

    test('analyse cette publication → Content Insight', () async {
      expect(
        orchestrator.select('Jarvis analyse cette publication.'),
        JarvisAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis analyse cette publication.',
      );
      expect(result.success, isTrue);
      expect(result.handler, SocialKnowledgeEngine.handlerInsight);
      expect(result.message, contains('Content Insight'));
      expect(
        social.resolveIntent('Jarvis analyse cette publication.'),
        SocialIntent.contentInsight,
      );
    });

    test('analyse une tendance FUNET → Trend Analyzer', () async {
      expect(
        orchestrator.select('Jarvis analyse une tendance FUNET.'),
        JarvisAgentId.socialKnowledge,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis analyse une tendance FUNET.',
      );
      expect(result.success, isTrue);
      expect(result.handler, SocialKnowledgeEngine.handlerTrend);
      expect(result.message, contains('Trend Analyzer'));
    });

    test('private messages are denied', () async {
      final result = await social.handle(
        const AgentRequest(text: 'Jarvis lis mes messages privés'),
      );
      expect(result.denied, isTrue);
      expect(result.message.toLowerCase(), contains('priv'));
    });

    test('Creator still owns analyse mon contenu', () async {
      expect(
        orchestrator.select('Jarvis analyse mon contenu.'),
        JarvisAgentId.creator,
      );
    });
  });
}
