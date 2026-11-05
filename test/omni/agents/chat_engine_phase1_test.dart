import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agent_contract.dart';
import 'package:funet/omni/agents/chat/chat_engine.dart';
import 'package:funet/omni/agents/chat/chat_session_context.dart';
import 'package:funet/omni/agents/orchestrator/agent_router.dart';

void main() {
  test('ChatEngine is registered agent id', () {
    final engine = ChatEngine(preferCore: false);
    expect(engine.id, OmniAgentId.chat);
    expect(engine.code, 'CHAT_ENGINE');
  });

  test('ChatSessionContext payload uses snake_case Core keys', () {
    const ctx = ChatSessionContext(
      conversationId: 'c1',
      localUser: 'me',
      participants: ['Neville'],
    );
    final payload = ctx.toCorePayload();
    expect(payload['conversation_id'], 'c1');
    expect(payload['local_user'], 'me');
    expect(payload['participants'], ['Neville']);
  });

  test('AgentRouter routes chat utterances', () {
    final router = AgentRouter();
    expect(
      router.route('Envoie un message à Neville'),
      OmniAgentId.chat,
    );
    expect(
      router.route('Ouvre la conversation avec Aiko'),
      OmniAgentId.chat,
    );
  });

  test('ChatEngine handle offline returns prepared result', () async {
    final engine = ChatEngine(preferCore: false);
    final result = await engine.handle(
      const AgentRequest(text: 'Envoie un message à Neville'),
    );
    expect(result.success, isTrue);
    expect(result.agentId, OmniAgentId.chat);
    expect(result.prepared, isTrue);
  });
}
