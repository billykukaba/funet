import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/agents/agent_contract.dart';
import 'package:funet/omni/agents/discover/discover_engine.dart';
import 'package:funet/omni/agents/discover/discover_session_context.dart';
import 'package:funet/omni/agents/orchestrator/agent_registry.dart';
import 'package:funet/omni/agents/orchestrator/agent_router.dart';

void main() {
  test('DiscoverEngine is registered agent id', () {
    final engine = DiscoverEngine(preferCore: false);
    expect(engine.id, OmniAgentId.discover);
    expect(engine.code, 'DISCOVER_ENGINE');
  });

  test('DiscoverSessionContext payload uses snake_case Core keys', () {
    const ctx = DiscoverSessionContext(
      contentId: 'pub-1',
      section: 'trends',
      topicTitle: 'IA',
      activeAuthor: 'Neville',
    );
    final payload = ctx.toCorePayload();
    expect(payload['content_id'], 'pub-1');
    expect(payload['section'], 'trends');
    expect(payload['topic_title'], 'IA');
    expect(payload['active_author'], 'Neville');
    expect(payload['surface'], 'discover');
  });

  test('AgentRouter routes discover utterances', () {
    final router = AgentRouter();
    expect(
      router.route('Montre-moi les tendances IA'),
      OmniAgentId.discover,
    );
    expect(
      router.route('Montre-moi le classement des créateurs'),
      OmniAgentId.discover,
    );
    expect(
      router.route('Pourquoi cette publication est tendance ?'),
      OmniAgentId.discover,
    );
  });

  test('DiscoverEngine is in default registry', () {
    final registry = AgentRegistry();
    expect(registry.contains(OmniAgentId.discover), isTrue);
    expect(registry.get(OmniAgentId.discover), isA<DiscoverEngine>());
  });

  test('DiscoverEngine handle offline returns prepared result', () async {
    final engine = DiscoverEngine(preferCore: false);
    final result = await engine.handle(
      const AgentRequest(text: 'Montre-moi les tendances'),
    );
    expect(result.success, isTrue);
    expect(result.agentId, OmniAgentId.discover);
    expect(result.prepared, isTrue);
  });
}
