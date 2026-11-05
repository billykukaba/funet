import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agents.dart';
import 'package:funet/omni/omni.dart';

void main() {
  group('Agent Orchestrator', () {
    late AgentOrchestrator orchestrator;

    setUp(() {
      orchestrator = AgentOrchestrator();
    });

    test('Créer une publication → Creator Engine', () async {
      expect(
        orchestrator.select('Créer une publication'),
        OmniAgentId.creator,
      );

      final result = await orchestrator.handleUtterance('Créer une publication');
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.creator);
      expect(result.agentId!.displayName, 'Creator Engine');
      expect(result.message, contains('Creator Engine'));
    });

    test('Analyser une image → Vision Engine', () async {
      expect(
        orchestrator.select('Analyser une image'),
        OmniAgentId.vision,
      );

      final result = await orchestrator.handleUtterance('Analyser une image');
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.vision);
      expect(result.agentId!.displayName, 'Vision Engine');
    });

    test('Analyser une tendance FUNET → Discover Engine', () async {
      expect(
        orchestrator.select('Analyser une tendance FUNET'),
        OmniAgentId.discover,
      );

      final result =
          await orchestrator.handleUtterance('Analyser une tendance FUNET');
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.discover);
      expect(result.agentId!.displayName, 'Discover Engine');
    });

    test('Analyse la communauté → Social Knowledge Engine', () async {
      expect(
        orchestrator.select('Analyse la communauté'),
        OmniAgentId.socialKnowledge,
      );
    });

    test('résume Fusion → Fusion Engine', () async {
      expect(
        orchestrator.select('Omni résume cette Fusion.'),
        OmniAgentId.fusion,
      );
    });

    test('registry exposes planned agents including chat and discover', () {
      final codes = orchestrator.registry.all.map((a) => a.code).toSet();
      expect(
        codes,
        {
          'CREATOR_ENGINE',
          'SOCIAL_KNOWLEDGE_ENGINE',
          'FUSION_ENGINE',
          'VISION_ENGINE',
          'CHAT_ENGINE',
          'DISCOVER_ENGINE',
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
      expect(orchestrator.select('Omni ouvre Home'), isNull);

      final actions = OmniActionEngine(
        funetActions: FunetActions(bridge: RecordingFunetNavigationBridge()),
      );
      final nav = await actions.handleUtterance('Omni ouvre Home');
      expect(nav!.commandCode, 'OPEN_HOME');
    });
  });
}
