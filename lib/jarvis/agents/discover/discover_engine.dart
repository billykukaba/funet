import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/discover/discover_core_client.dart';
import 'package:funet/jarvis/agents/discover/discover_session_context.dart';
import 'package:funet/jarvis/agents/discover/discover_session_ops.dart';

export 'discover_core_client.dart';
export 'discover_session_context.dart';
export 'discover_session_ops.dart';

/// Optional hooks to FUNET Discover UI — no-op by default.
abstract class DiscoverFunetBridge {
  void openTrends({String? query});
  void openRankings({String? ranking});
  void openDiscoverSettings();
  void openContent({String? contentId});
  void applyCategoryFilter(String category);
}

abstract final class DiscoverBridgeHost {
  static DiscoverFunetBridge? live;
}

class NoopDiscoverFunetBridge implements DiscoverFunetBridge {
  @override
  void openTrends({String? query}) {}

  @override
  void openRankings({String? ranking}) {}

  @override
  void openDiscoverSettings() {}

  @override
  void openContent({String? contentId}) {}

  @override
  void applyCategoryFilter(String category) {}
}

/// Discover Engine — façade. Intelligence lives in JARVIS Core `discover_action`.
///
/// Phase 2: can request `execute=True` and apply UI side-effects via bridge/ops.
/// Pas de DiscoverSuperAgent.
class DiscoverEngine extends JarvisSpecializedAgent {
  DiscoverEngine({
    DiscoverFunetBridge? funetBridge,
    DiscoverSessionOps? sessionOps,
    DiscoverCoreClient? coreClient,
    bool preferCore = true,
  })  : _bridge = funetBridge ?? NoopDiscoverFunetBridge(),
        _sessionOps = sessionOps,
        _coreClient = coreClient ?? const DiscoverCoreClient(),
        _preferCore = preferCore;

  final DiscoverFunetBridge _bridge;
  final DiscoverSessionOps? _sessionOps;
  final DiscoverCoreClient _coreClient;
  final bool _preferCore;

  DiscoverFunetBridge get _effectiveBridge =>
      DiscoverBridgeHost.live ?? _bridge;

  DiscoverSessionOps? get _ops =>
      _sessionOps ?? DiscoverSessionOpsHost.live;

  DiscoverCoreClient get coreClient => _coreClient;

  static const String handlerEngine = 'discover_engine';
  static const String handlerCore = 'discover_core_bridge';
  static const String handlerSession = 'discover_session_ops';

  @override
  JarvisAgentId get id => JarvisAgentId.discover;

  Future<Map<String, dynamic>?> orchestrateRemote({
    required String text,
    required String userId,
    DiscoverSessionContext? context,
    bool execute = false,
    String? pendingPlanId,
    bool? confirm,
    String? pendingAmbiguityId,
    String? selectedCandidate,
  }) async {
    if (!_preferCore) return null;
    return _coreClient.orchestrate(
      text: text,
      userId: userId,
      context: context,
      execute: execute,
      pendingPlanId: pendingPlanId,
      confirm: confirm,
      pendingAmbiguityId: pendingAmbiguityId,
      selectedCandidate: selectedCandidate,
    );
  }

  Future<Map<String, dynamic>?> executeRemote({
    required String text,
    required String userId,
    DiscoverSessionContext? context,
  }) {
    return _coreClient.execute(
      text: text,
      userId: userId,
      context: context,
    );
  }

  Future<Map<String, dynamic>?> planRemote({
    required String text,
    required String userId,
    DiscoverSessionContext? context,
  }) {
    return _coreClient.plan(
      text: text,
      userId: userId,
      context: context,
    );
  }

  /// Apply Core plan step actions to FUNET UI (navigation only — no reasoning).
  Future<void> applyUiEffects(Map<String, dynamic> remote) async {
    final plan = remote['plan'];
    if (plan is! Map) return;
    final results = plan['results'];
    if (results is! List) return;
    for (final raw in results) {
      if (raw is! Map) continue;
      final action = raw['action']?.toString() ?? '';
      final ok = raw['success'] == true;
      if (!ok) continue;
      final result = raw['result'];
      final map = result is Map ? Map<String, dynamic>.from(result) : <String, dynamic>{};
      switch (action) {
        case 'openTrends':
          _effectiveBridge.openTrends(query: map['query']?.toString());
          await _ops?.openTrends(query: map['query']?.toString());
        case 'openRanking':
          _effectiveBridge.openRankings(ranking: map['ranking']?.toString());
          await _ops?.openRankings(
            ranking: map['ranking']?.toString(),
            period: map['period']?.toString(),
          );
        case 'openDiscoverSettings':
          _effectiveBridge.openDiscoverSettings();
          await _ops?.openDiscoverSettings();
        case 'openContent':
        case 'openPublication':
          _effectiveBridge.openContent(contentId: map['content_id']?.toString());
          await _ops?.openContent(contentId: map['content_id']?.toString());
        case 'applyCategory':
        case 'filterCategory':
        case 'changeDiscoverFilter':
          final cat = map['category']?.toString();
          if (cat != null && cat.isNotEmpty) {
            _effectiveBridge.applyCategoryFilter(cat);
            await _ops?.applyCategoryFilter(cat);
          }
        case 'updateDiscoverPreference':
          final prefs = map['preferences'];
          if (prefs is Map) {
            await _ops?.updatePreferences(Map<String, dynamic>.from(prefs));
          }
        default:
          break;
      }
    }
  }

  void openTrends({String? query}) =>
      _effectiveBridge.openTrends(query: query);

  void openRankings({String? ranking}) =>
      _effectiveBridge.openRankings(ranking: ranking);

  void openSettings() => _effectiveBridge.openDiscoverSettings();

  DiscoverSessionOps? get sessionOps => _ops;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    request.contextManager?.observe(request.text);

    if (_preferCore) {
      final remote = await orchestrateRemote(
        text: request.text,
        userId: 'local',
        execute: true,
      );
      if (remote != null && remote['status'] != 'FAILED') {
        await applyUiEffects(remote);
        return AgentResult.selected(
          agentId: id,
          message: (remote['message'] as String?) ??
              'Action Découvrir exécutée via JARVIS Core.',
          handler: handlerCore,
          prepared: remote['plan'] != null,
        );
      }
    }

    return AgentResult.selected(
      agentId: id,
      message:
          'Discover Engine prêt (Phase 2). Orchestration locale différée — '
          'JARVIS Core discover_action indisponible.',
      handler: handlerEngine,
      prepared: true,
    );
  }
}
