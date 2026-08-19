/// Jarvis Action Engine — host-agnostic command execution layer.
///
/// Separated from Jarvis Core: phrase → intent → registry → host action.
/// Live UI wiring: host app implements [HostNavigationBridge].
library;

export 'action_engine.dart';
export 'action_gateway.dart';
export 'command_registry.dart';
export 'host_actions.dart';
export 'intent_handler.dart';
