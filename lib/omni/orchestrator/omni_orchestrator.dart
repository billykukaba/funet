import 'package:funet/omni/agents/agent_contract.dart';
import 'package:funet/omni/agents/orchestrator/agent_orchestrator.dart';
import 'package:funet/omni/unified/omni_capability.dart';

/// Slot for a future or active capability — registration without full suite.
class CapabilitySlot {
  const CapabilitySlot({
    required this.capability,
    required this.ready,
    this.notes = '',
  });

  final OmniCapability capability;
  final bool ready;
  final String notes;
}

/// Principal orchestrator façade — coordinates capabilities, avoids conflicts.
///
/// Reuses [AgentOrchestrator] (no second routing brain). Future suites
/// (Memory/Voice/Creator/…) register here when built — not in this step.
class OmniOrchestrator {
  OmniOrchestrator({AgentOrchestrator? agentOrchestrator})
      : _agents = agentOrchestrator ?? AgentOrchestrator();

  final AgentOrchestrator _agents;

  AgentOrchestrator get agentOrchestrator => _agents;

  /// Planned / active capability map (Step 1: only agent suites marked ready).
  List<CapabilitySlot> get capabilitySlots => const [
        CapabilitySlot(
          capability: OmniCapability.safety,
          ready: true,
          notes: 'PermissionManager + Knowledge — fondation',
        ),
        CapabilitySlot(
          capability: OmniCapability.navigation,
          ready: true,
          notes: 'ActionGateway / OmniActionEngine',
        ),
        CapabilitySlot(
          capability: OmniCapability.creator,
          ready: true,
          notes: 'agents/creator — capacité interne',
        ),
        CapabilitySlot(
          capability: OmniCapability.fusion,
          ready: true,
          notes: 'agents/fusion — capacité interne',
        ),
        CapabilitySlot(
          capability: OmniCapability.social,
          ready: true,
          notes: 'agents/social — capacité interne',
        ),
        CapabilitySlot(
          capability: OmniCapability.vision,
          ready: true,
          notes: 'agents/vision — capacité interne',
        ),
        CapabilitySlot(
          capability: OmniCapability.chat,
          ready: true,
          notes: 'agents/chat — Phase 1 intelligence (Core chat_action)',
        ),
        CapabilitySlot(
          capability: OmniCapability.discover,
          ready: true,
          notes: 'agents/discover — Phase 1 intelligence (Core discover_action)',
        ),
        CapabilitySlot(
          capability: OmniCapability.memory,
          ready: false,
          notes: 'Étape ultérieure — Memory Engine (hooks MemoryManager existants)',
        ),
        CapabilitySlot(
          capability: OmniCapability.voice,
          ready: false,
          notes: 'Étape ultérieure — Voice Runtime',
        ),
        CapabilitySlot(
          capability: OmniCapability.translation,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
        CapabilitySlot(
          capability: OmniCapability.goal,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
        CapabilitySlot(
          capability: OmniCapability.learning,
          ready: false,
          notes: 'Préparé Tome 6/8 — non construit',
        ),
      ];

  bool isCapabilityReady(OmniCapability capability) {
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
    OmniAgentId id,
    String utterance, {
    bool allowUserMemory = false,
  }) {
    return _agents.invoke(id, utterance, allowUserMemory: allowUserMemory);
  }
}
