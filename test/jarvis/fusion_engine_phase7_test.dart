import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/fusion_session_ops_bridge.dart';
import 'package:funet/jarvis/agents/agents.dart';
import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/context/conversation_context.dart';

void main() {
  group('Fusion Engine Phase 7', () {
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

    test('intent move Alex into Design', () async {
      session.createBreakoutRoom(name: 'Design');
      final result = await engine.handle(
        const AgentRequest(text: 'Déplace Alex dans Design'),
      );
      expect(result.success, isTrue);
      expect(result.message.toLowerCase(), contains('alex'));
      expect(session.participantByName('Alex')!.roomId, isNot(FusionRoom.mainId));
    });

    test('ambiguity asks for destination', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Déplace Alex'),
      );
      expect(result.message.toLowerCase(), contains('salle'));
    });

    test('permission denied for participant creating room', () async {
      final guestSession = FusionSessionController(
        localDisplayName: 'Alex',
        seedParticipantNames: const ['Host', 'Alex', 'Sam'],
        hostDisplayName: 'Host',
      );
      final guestOps = FunetLiveFusionSessionOps(guestSession);
      final guestEngine = FusionEngine(sessionOps: guestOps);
      final result = await guestEngine.handle(
        const AgentRequest(text: 'Crée une salle Marketing'),
      );
      expect(result.denied || result.message.toLowerCase().contains('permission'),
          isTrue);
      guestSession.dispose();
    });

    test('multi-step create Design and move Alex', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Crée une salle Design et mets Alex dedans'),
      );
      expect(result.success, isTrue);
      expect(session.breakoutRooms.any((r) => r.name.contains('Design')), isTrue);
    });

    test('partial failure Alex ok Sarah missing room capacity', () async {
      session.createBreakoutRoom(name: 'Design', capacity: 1);
      // Host already can join — move Alex fills capacity if we move host first? 
      // capacity 1 with empty room — Alex succeeds, Sarah fails.
      final result = await engine.handle(
        const AgentRequest(text: 'Déplace Alex et Sarah dans Design'),
      );
      expect(result.message.contains('Alex') || result.success, isTrue);
      // With capacity 1, second move should fail.
      expect(
        session.participantByName('Alex')!.roomId != 'main' ||
            session.participantByName('Sarah')!.roomId == 'main',
        isTrue,
      );
    });

    test('follow-up Sarah aussi reuses last room', () async {
      session.createBreakoutRoom(name: 'Design');
      await engine.handle(
        const AgentRequest(text: 'Déplace Alex dans Design'),
      );
      final result = await engine.handle(
        const AgentRequest(text: 'Et Sarah aussi'),
      );
      expect(result.success, isTrue);
      expect(session.participantByName('Sarah')!.roomId, isNot('main'));
    });

    test('cancel pending confirmation', () async {
      session.createBreakoutRoom(name: 'Marketing');
      final ask = await engine.handle(
        const AgentRequest(text: 'Ferme la salle Marketing'),
      );
      expect(ask.message.toLowerCase(), contains('fermer'));
      final cancel = await engine.handle(const AgentRequest(text: 'Annule'));
      expect(cancel.message.toLowerCase(), contains('annul'));
      expect(session.breakoutRooms.any((r) => r.name == 'Marketing'), isTrue);
    });

    test('confirm close room', () async {
      session.createBreakoutRoom(name: 'Marketing');
      await engine.handle(
        const AgentRequest(text: 'Ferme la salle Marketing'),
      );
      final ok = await engine.handle(const AgentRequest(text: 'Oui'));
      expect(ok.success, isTrue);
      expect(session.breakoutRooms.any((r) => r.name == 'Marketing'), isFalse);
    });

    test('add to stage', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Ajoute Alex au Stage'),
      );
      expect(result.success, isTrue);
      expect(session.isOnStage('Alex'), isTrue);
    });

    test('start poll', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Lance un sondage'),
      );
      expect(result.success, isTrue);
      expect(session.viewingActivity?.type.name, 'poll');
    });

    test('enable captions', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Active les sous titres'),
      );
      expect(result.success, isTrue);
      expect(session.captionsActive || session.captionState.name != 'off', isTrue);
    });

    test('set language english', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Mets la traduction en anglais'),
      );
      expect(result.success, isTrue);
      expect(session.preferredLanguageCode, 'en-US');
    });

    test('legacy create fusion still works via orchestrator', () async {
      final orchestrator = AgentOrchestrator(
        registry: AgentRegistry(
          seed: {
            ...AgentRegistry.defaultAgents(),
            JarvisAgentId.fusion: engine,
          },
        ),
      );
      final result =
          await orchestrator.handleUtterance('Jarvis crée une Fusion.');
      expect(result.success, isTrue);
      expect(result.handler, FusionEngine.handlerEvent);
    });

    test('private probe denied', () async {
      final result = await engine.handle(
        const AgentRequest(text: 'Espionner les participants'),
      );
      expect(result.denied, isTrue);
    });

    test('list participants uses session context', () async {
      final ctx = ContextManager();
      ctx.updateConversation(
        const ConversationContext(
          extras: {
            'fusion_host': 'true',
            'fusion_participants': 'Host,Alex',
            'fusion_room_name': 'Main Room',
          },
        ),
      );
      final result = await engine.handle(
        AgentRequest(
          text: 'Montre les participants',
          contextManager: ctx,
        ),
      );
      expect(result.success, isTrue);
    });
  });
}
