import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agents.dart';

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
            OmniAgentId.creator: creator,
          },
        ),
      );
    });

    test('idée de publication → Creator Engine + Content Assistant', () async {
      expect(
        orchestrator.select('Omni donne-moi une idée de publication.'),
        OmniAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Omni donne-moi une idée de publication.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAssistant);
      expect(result.message.toLowerCase(), contains('idée'));
    });

    test('améliore description → Content Assistant', () async {
      expect(
        orchestrator.select('Omni améliore cette description.'),
        OmniAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Omni améliore cette description.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAssistant);
      expect(
        creator.resolveIntent('Omni améliore cette description.'),
        CreatorIntent.improveText,
      );
    });

    test('analyse mon contenu → Content Analyzer', () async {
      expect(
        orchestrator.select('Omni analyse mon contenu.'),
        OmniAgentId.creator,
      );

      final result = await orchestrator.handleUtterance(
        'Omni analyse mon contenu.',
      );
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.creator);
      expect(result.handler, CreatorEngine.handlerAnalyzer);
      expect(result.message, contains('Content Analyzer'));
      expect(
        creator.resolveIntent('Omni analyse mon contenu.'),
        CreatorIntent.analyzeContent,
      );
    });

    test('orchestrator still routes create publication to Creator', () async {
      final result =
          await orchestrator.handleUtterance('Créer une publication');
      expect(result.agentId, OmniAgentId.creator);
      expect(result.handler, CreatorEngine.handlerEngine);
    });
  });
}
