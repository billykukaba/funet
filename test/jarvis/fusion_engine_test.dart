import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agents.dart';
import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/context/conversation_context.dart';

void main() {
  group('Fusion Engine', () {
    late AgentOrchestrator orchestrator;
    late FusionEngine fusion;

    setUp(() {
      fusion = FusionEngine();
      orchestrator = AgentOrchestrator(
        registry: AgentRegistry(
          seed: {
            ...AgentRegistry.defaultAgents(),
            JarvisAgentId.fusion: fusion,
          },
        ),
      );
    });

    test('crée une Fusion → Fusion Engine + Event Manager', () async {
      expect(
        orchestrator.select('Jarvis crée une Fusion.'),
        JarvisAgentId.fusion,
      );

      final result =
          await orchestrator.handleUtterance('Jarvis crée une Fusion.');
      expect(result.success, isTrue);
      expect(result.agentId, JarvisAgentId.fusion);
      expect(result.handler, FusionEngine.handlerEvent);
      expect(result.message, contains('Event Manager'));
    });

    test('résume cette Fusion → Fusion Analyzer', () async {
      expect(
        orchestrator.select('Jarvis résume cette Fusion.'),
        JarvisAgentId.fusion,
      );

      final result =
          await orchestrator.handleUtterance('Jarvis résume cette Fusion.');
      expect(result.success, isTrue);
      expect(result.handler, FusionEngine.handlerAnalyzer);
      expect(result.message, contains('Fusion Analyzer'));
      expect(
        fusion.resolveIntent('Jarvis résume cette Fusion.'),
        FusionIntent.summarize,
      );
    });

    test('montre les participants → Participant Manager + permissions',
        () async {
      expect(
        orchestrator.select('Jarvis montre les participants.'),
        JarvisAgentId.fusion,
      );

      final allowed =
          await orchestrator.handleUtterance('Jarvis montre les participants.');
      expect(allowed.success, isTrue);
      expect(allowed.handler, FusionEngine.handlerParticipants);
      expect(allowed.message, contains('Participant Manager'));

      final deniedEngine = FusionEngine(participantsPermissionDefault: false);
      final ctx = ContextManager();
      ctx.updateConversation(
        const ConversationContext(extras: {'fusion_host': 'false'}),
      );
      final denied = await deniedEngine.handle(
        AgentRequest(
          text: 'Jarvis montre les participants.',
          contextManager: ctx,
        ),
      );
      expect(denied.denied, isTrue);
      expect(denied.message.toLowerCase(), contains('permission'));
    });

    test('FUNET Fusion UI pages are not replaced (bridge is optional)', () async {
      final recording = _RecordingFusionBridge();
      final engine = FusionEngine(funetBridge: recording);
      await engine.handle(const AgentRequest(text: 'Jarvis crée une Fusion.'));
      expect(recording.setupOpened, isTrue);
    });
  });
}

class _RecordingFusionBridge implements FusionFunetBridge {
  var setupOpened = false;

  @override
  void openFusionSetup({String? joinCode}) => setupOpened = true;

  @override
  void openFusionCall({String? title}) {}

  @override
  void openFusionSummary({String? title}) {}
}
