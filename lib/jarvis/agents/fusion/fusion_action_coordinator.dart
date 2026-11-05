/// Multi-agent Fusion action coordinator (FUNET execution side).
///
/// Plans / permissions / agent selection align with jarvis-core FusionActionEngine.
/// FUNET [FusionSessionOps] executes; this class does not build Flutter widgets.
library;

import 'package:funet/jarvis/agents/fusion/fusion_automation.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_ops.dart';
import 'package:funet/jarvis/agents/fusion/fusion_specialized_agents.dart';

enum FusionPlanExecutionState {
  ready,
  waitingForConfirmation,
  running,
  partial,
  completed,
  cancelled,
  failed,
}

class FusionActionHistoryEntry {
  const FusionActionHistoryEntry({
    required this.at,
    required this.action,
    required this.agent,
    required this.success,
    required this.message,
  });

  final DateTime at;
  final String action;
  final String agent;
  final bool success;
  final String message;
}

class FusionCoordinatorResult {
  const FusionCoordinatorResult({
    required this.message,
    required this.state,
    this.denied = false,
    this.prepared = false,
    this.lastRoom,
    this.history = const [],
    this.openedSummary = false,
  });

  final String message;
  final FusionPlanExecutionState state;
  final bool denied;
  final bool prepared;
  final String? lastRoom;
  final List<FusionActionHistoryEntry> history;
  final bool openedSummary;
}

/// Executes [FusionActionPlan] with dependency batches + specialized agents.
class FusionActionCoordinator {
  FusionActionCoordinator({
    FusionSessionOps? ops,
    FusionAutomationStore? automations,
  })  : _ops = ops,
        automations = automations ?? FusionAutomationStore();

  FusionSessionOps? _ops;
  final FusionAutomationStore automations;
  final List<FusionActionHistoryEntry> history = [];
  FusionActionPlan? pendingPlan;
  String? lastMovedRoom;
  bool _cancelRequested = false;

  void attachOps(FusionSessionOps? ops) => _ops = ops;

  FusionSessionOps? get ops => _ops ?? FusionSessionOpsHost.live;

  void requestCancel() => _cancelRequested = true;

  FusionCoordinatorResult confirmPending({required bool confirm}) {
    final plan = pendingPlan;
    if (plan == null) {
      return FusionCoordinatorResult(
        message: confirm
            ? 'Aucune action en attente de confirmation.'
            : 'Rien à annuler.',
        state: FusionPlanExecutionState.ready,
      );
    }
    if (!confirm) {
      pendingPlan = null;
      return const FusionCoordinatorResult(
        message: 'Action annulée.',
        state: FusionPlanExecutionState.cancelled,
      );
    }
    pendingPlan = null;
    return executePlan(
      plan,
      ops?.currentContext(),
      alreadyConfirmed: true,
    );
  }

  FusionCoordinatorResult executePlan(
    FusionActionPlan plan,
    FusionSessionContext? ctx, {
    bool alreadyConfirmed = false,
  }) {
    final sessionOps = ops;
    if (sessionOps == null) {
      return FusionCoordinatorResult(
        message:
            'Plan Fusion préparé (${plan.steps.length} étape(s)) — '
            'session Call non attachée.',
        state: FusionPlanExecutionState.ready,
        prepared: true,
      );
    }

    if (plan.requireConfirmation && !alreadyConfirmed) {
      pendingPlan = plan;
      return FusionCoordinatorResult(
        message: plan.confirmationPrompt ?? 'Confirmer cette action Fusion ?',
        state: FusionPlanExecutionState.waitingForConfirmation,
        prepared: true,
      );
    }

    _cancelRequested = false;
    final executor = FusionStepExecutor(sessionOps);
    final batches = _batches(plan);

    for (final batch in batches) {
      if (_cancelRequested) {
        return FusionCoordinatorResult(
          message: 'Plan interrompu. ${plan.summarize()}',
          state: FusionPlanExecutionState.cancelled,
          lastRoom: lastMovedRoom,
          history: List.unmodifiable(history),
        );
      }

      // Independent steps in a parallel group run sequentially here for
      // correctness on a single session controller (no true threads).
      for (final step in batch) {
        final result = executor.execute(step, ctx);
        plan.results.add(result);
        final agent = step.agentCode ?? agentForAction(step.action).code;
        history.add(
          FusionActionHistoryEntry(
            at: DateTime.now(),
            action: step.action,
            agent: agent,
            success: result.success,
            message: result.message,
          ),
        );
        if (result.success && step.action == 'moveParticipant') {
          lastMovedRoom = step.room;
        }
        if (result.success && step.action == 'createRoom') {
          lastMovedRoom = step.room;
        }
        // Refresh context after success
        if (result.success) {
          ctx = sessionOps.currentContext() ?? ctx;
        }
      }
    }

    final denied = plan.results.any((r) => r.permissionDenied);
    final ok = plan.results.where((r) => r.success).length;
    final fail = plan.results.length - ok;
    final state = fail == 0
        ? FusionPlanExecutionState.completed
        : (ok == 0
            ? FusionPlanExecutionState.failed
            : FusionPlanExecutionState.partial);

    if (denied && ok == 0) {
      return FusionCoordinatorResult(
        message: plan.summarize(),
        state: state,
        denied: true,
        lastRoom: lastMovedRoom,
        history: List.unmodifiable(history),
      );
    }

    return FusionCoordinatorResult(
      message: plan.summarize(),
      state: state,
      lastRoom: lastMovedRoom,
      history: List.unmodifiable(history),
    );
  }

  FusionCoordinatorResult runAutomationEvent(
    String event, {
    String? roomId,
    FusionSessionContext? ctx,
  }) {
    final rules = automations.dispatch(event, roomId: roomId);
    if (rules.isEmpty) {
      return const FusionCoordinatorResult(
        message: 'Aucune automation déclenchée.',
        state: FusionPlanExecutionState.completed,
      );
    }
    final sessionOps = ops;
    if (sessionOps == null) {
      return FusionCoordinatorResult(
        message: '${rules.length} automation(s) prêtes — session non attachée.',
        state: FusionPlanExecutionState.ready,
        prepared: true,
      );
    }
    final executor = FusionStepExecutor(sessionOps);
    final messages = <String>[];
    var openedSummary = false;
    for (final rule in rules) {
      if (rule.requiresConfirmation) {
        messages.add('Confirmation requise pour ${rule.action}.');
        continue;
      }
      final step = FusionPlanStep(
        action: rule.action,
        label: rule.action,
        room: rule.roomId ?? roomId,
        value: rule.parameters['enabled'] == true
            ? 'on'
            : (rule.parameters['enabled'] == false ? 'off' : null),
        agentCode: agentForAction(rule.action).code,
      );
      if (rule.action == 'requestSummary') {
        openedSummary = true;
        messages.add('Préparation du résumé (automation FusionEnded).');
        history.add(
          FusionActionHistoryEntry(
            at: DateTime.now(),
            action: rule.action,
            agent: FusionSpecializedAgentId.summary.code,
            success: true,
            message: 'requestSummary',
          ),
        );
        continue;
      }
      final result = executor.execute(step, ctx ?? sessionOps.currentContext());
      messages.add(result.message);
      history.add(
        FusionActionHistoryEntry(
          at: DateTime.now(),
          action: rule.action,
          agent: agentForAction(rule.action).code,
          success: result.success,
          message: result.message,
        ),
      );
    }
    return FusionCoordinatorResult(
      message: messages.join(' '),
      state: FusionPlanExecutionState.completed,
      history: List.unmodifiable(history),
      openedSummary: openedSummary,
    );
  }

  List<List<FusionPlanStep>> _batches(FusionActionPlan plan) {
    final done = <String>{};
    final remaining = List<FusionPlanStep>.from(plan.steps);
    final batches = <List<FusionPlanStep>>[];
    var idx = 0;
    // Assign synthetic ids if missing
    final ids = <FusionPlanStep, String>{};
    for (final s in plan.steps) {
      ids[s] = s.stepId ?? 's${idx++}';
    }

    while (remaining.isNotEmpty) {
      final ready = remaining.where((s) {
        final deps = s.dependsOn ?? const <String>[];
        return deps.every(done.contains);
      }).toList();
      final pick = ready.isEmpty ? [remaining.first] : ready;

      final groups = <String?, List<FusionPlanStep>>{};
      for (final s in pick) {
        groups.putIfAbsent(s.parallelGroup, () => []).add(s);
      }

      List<FusionPlanStep> batch;
      if (groups.length == 1 && groups.containsKey(null)) {
        batch = [groups[null]!.first];
      } else if (groups.keys.any((k) => k != null)) {
        batch = groups.entries.firstWhere((e) => e.key != null).value;
      } else {
        batch = [groups[null]!.first];
      }

      batches.add(batch);
      for (final s in batch) {
        done.add(ids[s]!);
        remaining.remove(s);
      }
    }
    return batches;
  }
}
