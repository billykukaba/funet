import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/orchestrator/agent_orchestrator.dart';
import 'package:funet/jarvis/unified/jarvis_capability.dart';

/// Slot for a future or active capability — registration without full suite.
class CapabilitySlot {
  const CapabilitySlot({
    required this.capability,
    required this.ready,
    this.notes = '',
  });

  final JarvisCapability capability;
  final bool ready;
  final String notes;
}

/// Principal orchestrator façade — coordinates capabilities, avoids conflicts.
///
/// Reuses [AgentOrchestrator] (no second routing brain). Future suites
/// (Memory/Voice/Creator/…) register here when built — not in this step.
class JarvisOrchestrator {
  JarvisOrchestrator({AgentOrchestrator? agentOrchestrator})
      : _agents = agentOrchestrator ?? AgentOrchestrator();

  final AgentOrchestrator _agents;

  AgentOrchestrator get agentOrchestrator => _agents;

  /// Planned / active capability map (Step 1: only agent suites marked ready).
  List<CapabilitySlot> get capabilitySlots => const [
        CapabilitySlot(
          capability: JarvisCapability.safety,
          ready: true,
          notes: 'PermissionManager + Knowledge — fondation',
        ),
        CapabilitySlot(
          capability: JarvisCapability.navigation,
          ready: true,
          notes: 'ActionGateway / JarvisActionEngine',
        ),
        CapabilitySlot(
          capability: JarvisCapability.creator,
          ready: true,
          notes: 'agents/creator — capacité interne',
        ),
        CapabilitySlot(
          capability: JarvisCapability.fusion,
          ready: true,
          notes: 'agents/fusion — capacité interne',
        ),
        CapabilitySlot(
          capability: JarvisCapability.social,
          ready: true,
          notes: 'agents/social — capacité interne',
        ),
        CapabilitySlot(
          capability: JarvisCapability.vision,
          ready: true,
          notes: 'agents/vision — capacité interne',
        ),
        CapabilitySlot(
          capability: JarvisCapability.chat,
          ready: true,
          notes: 'agents/chat — Phase 1 intelligence (Core chat_action)',
        ),
        CapabilitySlot(
          capability: JarvisCapability.discover,
          ready: true,
          notes: 'agents/discover — Phase 1 intelligence (Core discover_action)',
        ),
        CapabilitySlot(
          capability: JarvisCapability.memory,
          ready: false,
          notes: 'Étape ultérieure — Memory Engine (hooks MemoryManager existants)',
        ),
        CapabilitySlot(
          capability: JarvisCapability.voice,
          ready: false,
          notes: 'Étape ultérieure — Voice Runtime',
        ),
        CapabilitySlot(
          capability: JarvisCapability.translation,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
        CapabilitySlot(
          capability: JarvisCapability.goal,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
        CapabilitySlot(
          capability: JarvisCapability.learning,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
      ];

  bool isCapabilityReady(JarvisCapability capability) {
    return capabilitySlots.any((s) => s.capability == capability && s.ready);
  }

  /// Route an utterance to a specialized capability (internal only).
  Future<AgentResult> invokeCapability(
    String utterance, {
    bool allowUserMemory = false,
  }) {
    return _agents.handleUtterance(
      utterance,
      allowUserMemory: allowUserMemory,
    );
  }

  Future<AgentResult> invokeAgent(
    JarvisAgentId id,
    String utterance, {
    bool allowUserMemory = false,
  }) {
    return _agents.invoke(id, utterance, allowUserMemory: allowUserMemory);
  }
}
