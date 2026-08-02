import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/orchestrator/agent_registry.dart';
import 'package:funet/jarvis/agents/orchestrator/agent_router.dart';
import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/knowledge/internal_knowledge.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';
import 'package:funet/jarvis/security/memory_permission.dart';
import 'package:funet/jarvis/security/permission_manager.dart';

/// Chooses and invokes the right specialized agent.
///
/// Independent of Jarvis Core internals — Core / Voice / Action may call
/// [handleUtterance] without replacing existing pipelines.
class AgentOrchestrator {
  AgentOrchestrator({
    AgentRouter? router,
    AgentRegistry? registry,
    ContextManager? contextManager,
    MemoryManager? memoryManager,
    PermissionManager? permissionManager,
    InternalKnowledge? internalKnowledge,
  })  : _router = router ?? AgentRouter(),
        _registry = registry ?? AgentRegistry(),
        _contextManager = contextManager,
        _memoryManager = memoryManager,
        _permissionManager =
            permissionManager ?? const PermissionManager(),
        _internalKnowledge = internalKnowledge ?? InternalKnowledge();

  final AgentRouter _router;
  final AgentRegistry _registry;
  final ContextManager? _contextManager;
  final MemoryManager? _memoryManager;
  final PermissionManager _permissionManager;
  final InternalKnowledge _internalKnowledge;

  AgentRouter get router => _router;
  AgentRegistry get registry => _registry;

  /// Analyze request → identify domain → call agent → return result.
  Future<AgentResult> handleUtterance(
    String utterance, {
    bool allowUserMemory = false,
  }) async {
    final text = utterance.trim();
    if (text.isEmpty) {
      return AgentResult.unrouted('Demande vide.');
    }

    if (_permissionManager.isSensitiveText(text)) {
      return AgentResult.denied(
        'Cette demande touche des données sensibles et ne peut pas '
        'être traitée par un agent sans contrôle supplémentaire.',
      );
    }

    // Internal probes must never be answered by specialized agents.
    final lowered = text.toLowerCase();
    if (lowered.contains('tome 5') ||
        lowered.contains('bible interne') ||
        lowered.contains('architecture interne') ||
        lowered.contains('agents internes')) {
      return AgentResult.denied(
        _permissionManager.internalDeniedMessage(_internalKnowledge),
      );
    }

    _contextManager?.observe(text);

    final agentId = _router.route(text);
    if (agentId == null) {
      return AgentResult.unrouted(
        'Aucun agent spécialisé ne correspond à cette demande.',
      );
    }

    return invoke(agentId, text, allowUserMemory: allowUserMemory);
  }

  /// Invoke a known agent directly (tests / Core hooks).
  Future<AgentResult> invoke(
    JarvisAgentId agentId,
    String text, {
    bool allowUserMemory = false,
  }) async {
    final agent = _registry.get(agentId);
    if (agent == null) {
      return AgentResult.unrouted(
        'Agent ${agentId.code} non enregistré.',
      );
    }

    final memory = _memoryManager;
    final memoryAllowed = allowUserMemory &&
        memory != null &&
        memory.permission.canAccess(MemoryAccessScope.userPreference);

    return agent.handle(
      AgentRequest(
        text: text,
        contextManager: _contextManager,
        memoryManager: _memoryManager,
        allowUserMemory: memoryAllowed,
      ),
    );
  }

  /// Which agent would be selected (no execution).
  JarvisAgentId? select(String utterance) => _router.route(utterance);
}
