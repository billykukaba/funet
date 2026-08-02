import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agents.dart';

void main() {
  group('Creator Engine', () {
    late AgentOrchestrator orchestrator;
    late CreatorEngine creator;

    setUp(() {
      creator = CreatorEngine();
      orchestrator = AgentOrchestrator(
        registry: AgentRegistry(
          seed: {
            ...AgentRegistry.defaultAgents(),
            JarvisAgentId.creator: creator,
          },
        ),
      );
    });

    test('idée de publication → Creator Engine + Content Assistant', () async {
      expect(
        orchestrator.select('Jarvis donne-moi une idée de publication.'),
        JarvisAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis donne-moi une idée de publication.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAssistant);
      expect(result.message.toLowerCase(), contains('idée'));
    });

    test('améliore description → Content Assistant', () async {
      expect(
        orchestrator.select('Jarvis améliore cette description.'),
        JarvisAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis améliore cette description.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAssistant);
      expect(
        creator.resolveIntent('Jarvis améliore cette description.'),
        CreatorIntent.improveText,
      );
    });

    test('analyse mon contenu → Content Analyzer', () async {
      expect(
        orchestrator.select('Jarvis analyse mon contenu.'),
        JarvisAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Jarvis analyse mon contenu.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAnalyzer);
      expect(result.message, contains('Content Analyzer'));
      expect(
        creator.resolveIntent('Jarvis analyse mon contenu.'),
        CreatorIntent.analyzeContent,
      );
    });

    test('orchestrator still routes create publication to Creator', () async {
      final result =
          await orchestrator.handleUtterance('Créer une publication');
      expect(result.agentId, JarvisAgentId.creator);
      expect(result.handler, CreatorEngine.handlerEngine);
    });
  });
}
