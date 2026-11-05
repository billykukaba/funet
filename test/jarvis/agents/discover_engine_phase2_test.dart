import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/discover/discover_engine.dart';
import 'package:funet/jarvis/agents/discover/discover_session_context.dart';
import 'package:funet/jarvis/agents/discover/discover_session_ops.dart';

void main() {
  test('DiscoverSessionOps recording tracks navigation actions', () async {
    final ops = RecordingDiscoverSessionOps();
    await ops.openTrends(query: 'IA');
    await ops.openRankings(ranking: 'creators');
    await ops.applyCategoryFilter('ia');
    await ops.updatePreferences({'language': 'FR'});
    expect(ops.calls, contains('openTrends:IA'));
    expect(ops.calls, contains('openRankings:creators:'));
    expect(ops.activeCategory, 'ia');
    expect(ops.preferences['language'], 'FR');
  });

  test('DiscoverEngine applyUiEffects drives session ops', () async {
    final ops = RecordingDiscoverSessionOps();
    final engine = DiscoverEngine(
      preferCore: false,
      sessionOps: ops,
      funetBridge: NoopDiscoverFunetBridge(),
    );
    await engine.applyUiEffects({
      'plan': {
        'results': [
          {
            'success': true,
            'action': 'openTrends',
            'result': {'query': 'IA'},
          },
          {
            'success': true,
            'action': 'applyCategory',
            'result': {'category': 'robotique'},
          },
        ],
      },
    });
    expect(ops.calls, contains('openTrends:IA'));
    expect(ops.activeCategory, 'robotique');
  });

  test('DiscoverSessionContext includes Phase 2 fields', () {
    const ctx = DiscoverSessionContext(
      contentId: 'pub-1',
      publicationId: 'pub-1',
      authorId: 'a1',
      conversationContextId: 'conv-1',
      rankingPeriod: 'week',
    );
    final payload = ctx.toCorePayload();
    expect(payload['publication_id'], 'pub-1');
    expect(payload['author_id'], 'a1');
    expect(payload['conversation_context_id'], 'conv-1');
    expect(payload['ranking_period'], 'week');
  });

  test('DiscoverEngine offline handle still prepared', () async {
    final engine = DiscoverEngine(preferCore: false);
    final result = await engine.handle(
      const AgentRequest(text: 'Montre-moi les tendances'),
    );
    expect(result.success, isTrue);
    expect(result.agentId, JarvisAgentId.discover);
    expect(result.prepared, isTrue);
  });
}
