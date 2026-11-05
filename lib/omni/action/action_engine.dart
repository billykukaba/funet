import 'package:funet/omni/action/command_registry.dart';
import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/action/intent_handler.dart';
import 'package:funet/omni/models/omni_models.dart';

/// Execution layer: intent → FUNET command → result.
///
/// Independent from Omni Core internals. Core may *prepare* actions;
/// this engine *executes* them in the FUNET UI.
///
/// Pipeline:
/// Intent Recognition → [OmniActionEngine] → FUNET → Result
class OmniActionEngine {
  OmniActionEngine({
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

  /// Execute a Core-prepared [OmniActionPlan] when present.
  Future<FunetActionResult?> executePlan(OmniActionPlan plan) async {
    final id = _mapPrepared(plan.action);
    if (id == null) return null;
    return _funetActions.execute(
      id,
      searchQuery: plan.payload['query'],
    );
  }

  FunetCommandId? _mapPrepared(OmniPreparedAction action) {
    switch (action) {
      case OmniPreparedAction.openHome:
        return FunetCommandId.openHome;
      case OmniPreparedAction.openChat:
        return FunetCommandId.openChat;
      case OmniPreparedAction.openFlow:
        return FunetCommandId.openFlow;
      case OmniPreparedAction.openProfile:
        return FunetCommandId.openProfile;
      case OmniPreparedAction.searchUser:
        return FunetCommandId.searchUser;
      case OmniPreparedAction.none:
        return null;
    }
  }
}
