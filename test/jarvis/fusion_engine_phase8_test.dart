import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/fusion_session_ops_bridge.dart';
import 'package:funet/jarvis/agents/agents.dart';

void main() {
  group('Fusion Engine Phase 8', () {
    late FusionSessionController session;
    late FunetLiveFusionSessionOps ops;
    late FusionEngine engine;

    setUp(() {
      session = FusionSessionController(
        localDisplayName: 'Host',
        seedParticipantNames: const ['Host', 'Alex', 'Sarah', 'Sam'],
      );
      ops = FunetLiveFusionSessionOps(session);
      FusionSessionOpsHost.live = ops;
      engine = FusionEngine(sessionOps: ops);
    });

    tearDown(() {
      FusionSessionOpsHost.live = null;
      session.dispose();
    });

    test('single action add to stage via specialized agent', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Ajoute Alex au Stage'),
      );
      expect(result.success, isTrue);
      expect(session.isOnStage('Alex'), isTrue);
    });

    test('multi-step create then move with dependencies', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Crée une salle Design et mets Alex dedans'),
      );
      expect(result.success, isTrue);
      expect(session.breakoutRooms.any((r) => r.name.contains('Design')), isTrue);
      expect(session.participantByName('Alex')!.roomId, isNot('main'));
    });

    test('partial failure continues', () async {
      session.createBreakoutRoom(name: 'Design', capacity: 1);
      final result = await engine.handle(
        const AgentRequest(text: 'Déplace Alex et Sarah dans Design'),
      );
      expect(result.message.contains('Alex') || result.message.contains('Sarah'), isTrue);
    });

    test('confirmation then cancel', () async {
      session.createBreakoutRoom(name: 'Marketing');
      final ask = await engine.handle(
        const AgentRequest(text: 'Ferme la salle Marketing'),
      );
      expect(
        ask.message.toLowerCase().contains('confirm') ||
            ask.message.toLowerCase().contains('ferm'),
        isTrue,
      );
      final cancel = await engine.handle(const AgentRequest(text: 'Annule'));
      expect(cancel.message.toLowerCase(), contains('annul'));
      expect(session.breakoutRooms.any((r) => r.name == 'Marketing'), isTrue);
    });

    test('follow-up context Sarah aussi', () async {
      session.createBreakoutRoom(name: 'Design');
      await engine.handle(const AgentRequest(text: 'Déplace Alex dans Design'));
      final result =
          await engine.handle(const AgentRequest(text: 'Et Sarah aussi'));
      expect(result.success, isTrue);
      expect(session.participantByName('Sarah')!.roomId, isNot('main'));
    });

    test('automation FusionEnded prepares summary', () async {
      final created = await engine.handle(
        const AgentRequest(
          text: 'À la fin de cette Fusion, fais-moi le résumé',
        ),
      );
      expect(created.message.toLowerCase(), contains('automation'));
      expect(engine.automations.rules, isNotEmpty);

      final fired = engine.coordinator.runAutomationEvent('FusionEnded');
      expect(fired.openedSummary, isTrue);

      engine.automations.cancel(engine.automations.rules.first.id);
      final again = engine.coordinator.runAutomationEvent('FusionEnded');
      expect(again.openedSummary, isFalse);
    });

    test('permission participant cannot create room', () async {
      final guest = FusionSessionController(
        localDisplayName: 'Alex',
        seedParticipantNames: const ['Host', 'Alex'],
        hostDisplayName: 'Host',
      );
      final guestOps = FunetLiveFusionSessionOps(guest);
      final guestEngine = FusionEngine(sessionOps: guestOps);
      final result = await guestEngine.handle(
        const AgentRequest(text: 'Crée une salle Marketing'),
      );
      expect(result.denied || result.message.toLowerCase().contains('permission'),
          isTrue);
      guest.dispose();
    });

    test('action history records agents', () async {
      await engine.handle(const AgentRequest(text: 'Ajoute Alex au Stage'));
      expect(engine.coordinator.history, isNotEmpty);
    });
  });
}
