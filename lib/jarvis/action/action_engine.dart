import 'package:funet/jarvis/action/command_registry.dart';
import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/action/intent_handler.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Execution layer: intent → FUNET command → result.
///
/// Independent from Jarvis Core internals. Core may *prepare* actions;
/// this engine *executes* them in the FUNET UI.
///
/// Pipeline:
/// Intent Recognition → [JarvisActionEngine] → FUNET → Result
class JarvisActionEngine {
  JarvisActionEngine({
    IntentHandler? intentHandler,
    CommandRegistry? registry,
    FunetActions? funetActions,
  }) : _registry = registry ?? CommandRegistry() {
    _intentHandler =
        intentHandler ?? IntentHandler(registry: _registry);
    _funetActions =
        funetActions ?? FunetActions(registry: _registry);
  }

  final CommandRegistry _registry;
  late final IntentHandler _intentHandler;
  late final FunetActions _funetActions;

  CommandRegistry get registry => _registry;
  IntentHandler get intentHandler => _intentHandler;
  FunetActions get funetActions => _funetActions;

  /// Receive a natural-language intention, identify + execute the command.
  Future<FunetActionResult?> handleUtterance(String utterance) async {
    final command = _intentHandler.parse(utterance);
    if (command == null) return null;
    return executeCommand(command.id);
  }

  /// Execute a known command id.
  Future<FunetActionResult> executeCommand(FunetCommandId id) {
    return _funetActions.execute(id);
  }

  /// Execute a Core-prepared [JarvisActionPlan] when present.
  Future<FunetActionResult?> executePlan(JarvisActionPlan plan) async {
    final id = _mapPrepared(plan.action);
    if (id == null) return null;
    return _funetActions.execute(
      id,
      searchQuery: plan.payload['query'],
    );
  }

  FunetCommandId? _mapPrepared(JarvisPreparedAction action) {
    switch (action) {
      case JarvisPreparedAction.openHome:
        return FunetCommandId.openHome;
      case JarvisPreparedAction.openChat:
        return FunetCommandId.openChat;
      case JarvisPreparedAction.openFlow:
        return FunetCommandId.openFlow;
      case JarvisPreparedAction.openProfile:
        return FunetCommandId.openProfile;
      case JarvisPreparedAction.searchUser:
        return FunetCommandId.searchUser;
      case JarvisPreparedAction.none:
        return null;
    }
  }
}
