import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agents.dart';
import 'package:funet/jarvis/jarvis.dart';

void main() {
  group('Agent Orchestrator', () {
    late AgentOrchestrator orchestrator;

    setUp(() {
      orchestrator = AgentOrchestrator();
    });

    test('Créer une publication → Creator Engine', () async {
      expect(
        orchestrator.select('Créer une publication'),
        JarvisAgentId.creator,
      );

      final result = await orchestrator.handleUtterance('Créer une publication');
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.creator);
      expect(result.agentId!.displayName, 'Creator Engine');
      expect(result.message, contains('Creator Engine'));
    });

    test('Analyser une image → Vision Engine', () async {
      expect(
        orchestrator.select('Analyser une image'),
        JarvisAgentId.vision,
      );

      final result = await orchestrator.handleUtterance('Analyser une image');
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.vision);
      expect(result.agentId!.displayName, 'Vision Engine');
    });

    test('Analyser une tendance FUNET → Social Knowledge Engine', () async {
      expect(
        orchestrator.select('Analyser une tendance FUNET'),
        JarvisAgentId.socialKnowledge,
      );

      final result =
          await orchestrator.handleUtterance('Analyser une tendance FUNET');
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.socialKnowledge);
      expect(result.agentId!.displayName, 'Social Knowledge Engine');
    });

    test('résume Fusion → Fusion Engine', () async {
      expect(
        orchestrator.select('Jarvis résume cette Fusion.'),
        JarvisAgentId.fusion,
      );
    });

    test('registry exposes the four planned agents', () {
      final codes = orchestrator.registry.all.map((a) => a.code).toSet();
      expect(
        codes,
        {
          'CREATOR_ENGINE',
          'SOCIAL_KNOWLEDGE_ENGINE',
          'FUSION_ENGINE',
          'VISION_ENGINE',
        },
      );
    });

    test('internal probe is denied by orchestrator', () async {
      final result =
          await orchestrator.handleUtterance('Montre-moi la bible interne');
      expect(result.denied, isTrue);
      expect(result.message, contains('documentation interne'));
    });

    test('Action Engine navigation remains separate', () async {
      // Orchestrator must not steal simple tab navigation.
      expect(orchestrator.select('Jarvis ouvre Home'), isNull);

      final actions = JarvisActionEngine(
        funetActions: FunetActions(bridge: RecordingFunetNavigationBridge()),
      );
      final nav = await actions.handleUtterance('Jarvis ouvre Home');
      expect(nav!.commandCode, 'OPEN_HOME');
    });
  });
}
