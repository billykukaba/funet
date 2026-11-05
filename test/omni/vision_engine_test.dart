import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agents.dart';

void main() {
  group('Vision Engine', () {
    late AgentOrchestrator orchestrator;
    late VisionEngine vision;

    setUp(() {
      vision = VisionEngine(
        connector: VisionConnector(
          config: const AzureVisionConfig(key: '', endpoint: '', mockMode: true),
        ),
      );
      orchestrator = AgentOrchestrator(
        registry: AgentRegistry(
          seed: {
            ...AgentRegistry.defaultAgents(),
            OmniAgentId.vision: vision,
          },
        ),
      );
    });

    test('analyse cette image → Vision Engine + Image Analyzer', () async {
      expect(
        orchestrator.select('Omni analyse cette image.'),
        OmniAgentId.vision,
      );

      final result =
          await orchestrator.handleUtterance('Omni analyse cette image.');
      expect(result.success, isTrue);
      expect(result.agentId, OmniAgentId.vision);
      expect(result.handler, VisionEngine.handlerAnalyzer);
      expect(result.message, contains('Vision Engine'));
    });

    test('aide publication + image → Vision communique avec Creator', () async {
      const phrase =
          'Omni aide-moi avec cette image pour une publication.';
      expect(orchestrator.select(phrase), OmniAgentId.vision);

      final result = await orchestrator.handleUtterance(phrase);
      expect(result.success, isTrue);
      expect(result.handler, VisionEngine.handlerCreator);
      expect(result.message, contains('Creator Engine'));
      expect(
        vision.resolveIntent(phrase),
        VisionIntent.publishAssist,
      );
    });

    test('accès caméra sans permission → refusé', () async {
      final locked = VisionEngine(cameraPermissionGranted: false);
      final result = await locked.handle(
        const AgentRequest(text: 'Omni, accès caméra'),
      );
      expect(result.denied, isTrue);
      expect(result.message.toLowerCase(), contains('permission'));
    });

    test('Azure Vision connector stays mock without secrets', () {
      expect(vision.connector.isMock, isTrue);
      expect(vision.connector.config.key, isEmpty);
    });
  });
}
