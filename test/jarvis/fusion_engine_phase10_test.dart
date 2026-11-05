import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/fusion/fusion_core_client.dart';
import 'package:funet/jarvis/agents/fusion/fusion_engine.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';

void main() {
  group('Phase 10 — Universal Context payload + Core bridge contract', () {
    test('FusionSessionContext.toCorePayload aligns with Core snapshot keys', () {
      const ctx = FusionSessionContext(
        fusionId: 'fx10',
        fusionTitle: 'Review',
        localUser: 'Billy',
        localRole: 'host',
        viewingRoomId: 'main',
        viewingRoomName: 'Main Room',
        participants: ['Billy', 'Neville'],
        participantRoles: {'Billy': 'host', 'Neville': 'participant'},
        rooms: [
          FusionRoomSnapshot(id: 'main', name: 'Main Room', isMain: true),
          FusionRoomSnapshot(id: 'r1', name: 'Projet'),
        ],
        stagePrimary: 'Neville',
        stageParticipants: ['Neville'],
        captionsActive: true,
        preferredLanguage: 'en',
        surface: 'chat',
      );

      final payload = ctx.toCorePayload();
      expect(payload['fusion_id'], 'fx10');
      expect(payload['local_user'], 'Billy');
      expect(payload['local_role'], 'host');
      expect(payload['participants'], ['Billy', 'Neville']);
      expect(payload['breakout_rooms'], ['Projet']);
      expect(payload['captions_active'], isTrue);
      expect(payload['preferred_language'], 'en');
      expect((payload['metadata'] as Map)['surface'], 'chat');
    });

    test('toExtras includes fusion_id and surface for conversation context', () {
      const ctx = FusionSessionContext(
        fusionId: 'fx10',
        surface: 'home',
        localRole: 'participant',
      );
      final extras = ctx.toExtras();
      expect(extras['fusion_id'], 'fx10');
      expect(extras['fusion_surface'], 'home');
    });

    test('FusionCoreClient constructs with default endpoints', () {
      const client = FusionCoreClient();
      expect(client, isA<FusionCoreClient>());
    });

    test('FusionEngine preferCore falls back when Core client returns FAILED',
        () async {
      final engine = FusionEngine(
        preferCore: true,
        coreClient: const FusionCoreClient(baseUrl: 'http://127.0.0.1:9'),
      );
      // Unreachable Core → local façade still answers.
      final result = await engine.handle(
        const AgentRequest(text: 'Liste les participants Fusion'),
      );
      expect(result.success || result.denied || result.message.isNotEmpty, isTrue);
      expect(result.handler, isNot(equals(FusionEngine.handlerCore)));
    });
  });
}
