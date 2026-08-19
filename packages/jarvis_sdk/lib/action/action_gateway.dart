import 'package:jarvis_sdk/action/action_engine.dart';
import 'package:jarvis_sdk/action/host_actions.dart';
import 'package:jarvis_sdk/engine/action_engine.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';

/// Passerelle d'actions host — prepare + execute via [HostActions].
class ActionGateway {
  ActionGateway({
    ActionEngine? preparationEngine,
    HostNavigationBridge? navigationBridge,
    JarvisActionEngine? executionEngine,
    HostActions? hostActions,
  })  : preparationEngine = preparationEngine ?? ActionEngine(),
        bridge = navigationBridge ?? NoopHostNavigationBridge(),
        _hostActions = hostActions,
        executionEngine = executionEngine ??
            JarvisActionEngine(
              funetActions: hostActions ??
                  HostActions(
                    bridge: navigationBridge ?? NoopHostNavigationBridge(),
                  ),
            );

  final ActionEngine preparationEngine;
  final HostNavigationBridge bridge;
  final JarvisActionEngine executionEngine;
  final HostActions? _hostActions;

  HostActions get hostActions =>
      _hostActions ?? HostActions(bridge: bridge);

  JarvisActionPlan prepare(JarvisIntent intent, String rawText) {
    return preparationEngine.prepare(intent, rawText);
  }

  Future<HostActionResult?> dispatchPlan(JarvisActionPlan plan) async {
    return executionEngine.dispatchPlan(plan);
  }

  Future<HostActionResult?> dispatchPrepared(Object plan) async {
    if (plan is JarvisActionPlan) return dispatchPlan(plan);
    return null;
  }
}
