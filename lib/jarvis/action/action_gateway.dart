import 'package:funet/jarvis/action/action_engine.dart';
import 'package:funet/jarvis/action/command_registry.dart';
import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/engine/action_engine.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Official communication point between JARVIS and FUNET actions.
///
/// Does **not** implement every FUNET feature — prepares the gateway for
/// progressive wiring via [JarvisActionEngine] / bridges.
///
/// Anti-doublon: wraps existing Action engines; does not replace them.
class ActionGateway {
  ActionGateway({
    JarvisActionEngine? executionEngine,
    ActionEngine? preparationEngine,
    FunetNavigationBridge? navigationBridge,
  })  : _prep = preparationEngine ?? ActionEngine(),
        _exec = executionEngine ??
            JarvisActionEngine(
              funetActions: FunetActions(
                bridge: navigationBridge ?? RecordingFunetNavigationBridge(),
              ),
            );

  final ActionEngine _prep;
  final JarvisActionEngine _exec;

  JarvisActionEngine get executionEngine => _exec;
  ActionEngine get preparationEngine => _prep;

  /// Prepare a Core plan without side effects (architecture hook).
  JarvisActionPlan prepare(JarvisIntent intent, String rawText) {
    return _prep.prepare(intent, rawText);
  }

  /// Execute a prepared plan when a bridge is available.
  Future<FunetActionResult?> dispatchPlan(JarvisActionPlan plan) {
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
