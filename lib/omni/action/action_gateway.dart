import 'package:funet/omni/action/action_engine.dart';
import 'package:funet/omni/action/command_registry.dart';
import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/engine/action_engine.dart';
import 'package:funet/omni/models/omni_models.dart';

/// Official communication point between OMNI and FUNET actions.
///
/// Does **not** implement every FUNET feature — prepares the gateway for
/// progressive wiring via [OmniActionEngine] / bridges.
///
/// Anti-doublon: wraps existing Action engines; does not replace them.
class ActionGateway {
  ActionGateway({
    OmniActionEngine? executionEngine,
    ActionEngine? preparationEngine,
    FunetNavigationBridge? navigationBridge,
  })  : _prep = preparationEngine ?? ActionEngine(),
        _exec = executionEngine ??
            OmniActionEngine(
              funetActions: FunetActions(
                bridge: navigationBridge ?? RecordingFunetNavigationBridge(),
              ),
            );

  final ActionEngine _prep;
  final OmniActionEngine _exec;

  OmniActionEngine get executionEngine => _exec;
  ActionEngine get preparationEngine => _prep;

  /// Prepare a Core plan without side effects (architecture hook).
  OmniActionPlan prepare(OmniIntent intent, String rawText) {
    return _prep.prepare(intent, rawText);
  }

  /// Execute a prepared plan when a bridge is available.
  Future<FunetActionResult?> dispatchPlan(OmniActionPlan plan) {
    return _exec.executePlan(plan);
  }

  /// Map utterance → FUNET command when IntentHandler recognizes it.
  Future<FunetActionResult?> dispatchUtterance(String utterance) {
    return _exec.handleUtterance(utterance);
  }

  Future<FunetActionResult> dispatchCommand(
    FunetCommandId id, {
    String? searchQuery,
  }) {
    return _exec.funetActions.execute(id, searchQuery: searchQuery);
  }
}
