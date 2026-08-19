import 'package:jarvis_sdk/action/command_registry.dart';
import 'package:jarvis_sdk/action/host_actions.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';

/// Moteur d'actions Jarvis (prepare + execute host commands).
class JarvisActionEngine {
  JarvisActionEngine({
    HostActions? funetActions,
  }) : _actions = funetActions ?? HostActions();

  final HostActions _actions;

  JarvisActionPlan planFromText(String text) {
    return const JarvisActionPlan(action: JarvisPreparedAction.none);
  }

  bool isActionable(JarvisActionPlan plan) =>
      plan.action != JarvisPreparedAction.none;

  Future<HostActionResult> executeCommand(HostCommandId id) {
    return _actions.execute(id);
  }

  Future<HostActionResult?> dispatchPlan(JarvisActionPlan plan) async {
    final id = switch (plan.action) {
      JarvisPreparedAction.openHome => HostCommandId.openHome,
      JarvisPreparedAction.openChat => HostCommandId.openChat,
      JarvisPreparedAction.openFlow => HostCommandId.openFlow,
      JarvisPreparedAction.openProfile => HostCommandId.openProfile,
      JarvisPreparedAction.searchUser => HostCommandId.searchUser,
      JarvisPreparedAction.none => null,
    };
    if (id == null) return null;
    final query = plan.payload['query']?.toString();
    return _actions.execute(id, searchQuery: query);
  }

  Future<HostActionResult?> executePlan(JarvisActionPlan plan) =>
      dispatchPlan(plan);
}
