/// Jarvis Action Engine — FUNET command execution layer.
///
/// Separated from Jarvis Core: phrase → intent → registry → FUNET action.
///
/// Live UI wiring: import `funet_root_bridge.dart` from the FUNET shell.
library;

export 'action_engine.dart';
export 'action_gateway.dart';
export 'command_registry.dart';
export 'funet_actions.dart';
export 'intent_handler.dart';
