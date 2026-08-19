import 'package:jarvis_sdk/action/command_registry.dart';

/// Result of a host-app action executed via [HostNavigationBridge].
class HostActionResult {
  const HostActionResult({
    required this.success,
    required this.commandId,
    required this.commandCode,
    this.message = '',
    this.targetPage,
    this.error,
  });

  final bool success;
  final HostCommandId commandId;
  final String commandCode;
  final String message;

  /// Human-readable page / surface opened (for tests & TTS).
  final String? targetPage;
  final String? error;

  factory HostActionResult.ok({
    required HostCommandId commandId,
    required String commandCode,
    required String targetPage,
    String message = '',
  }) {
    return HostActionResult(
      success: true,
      commandId: commandId,
      commandCode: commandCode,
      targetPage: targetPage,
      message: message.isEmpty ? 'Ouverture de $targetPage.' : message,
    );
  }

  factory HostActionResult.fail({
    required HostCommandId commandId,
    required String commandCode,
    required String error,
  }) {
    return HostActionResult(
      success: false,
      commandId: commandId,
      commandCode: commandCode,
      error: error,
      message: error,
    );
  }
}

/// Host contract: navigate without knowing host page classes.
///
/// Implemented by each app (FUNET, App B, …). Jarvis Core never imports
/// host UI — only this bridge.
abstract class HostNavigationBridge {
  void openHome();
  void openChat();
  void openFlow();
  void openProfile();
  void openUserSearch({String? query});
}

/// In-memory bridge for unit tests — records opened surfaces.
class RecordingHostNavigationBridge implements HostNavigationBridge {
  final List<String> opened = <String>[];
  String? lastSearchQuery;

  @override
  void openHome() => opened.add('home');

  @override
  void openChat() => opened.add('chat');

  @override
  void openFlow() => opened.add('flow');

  @override
  void openProfile() => opened.add('profile');

  @override
  void openUserSearch({String? query}) {
    lastSearchQuery = query;
    opened.add('user_search');
  }
}

/// No-op bridge (safe default when UI is not attached).
class NoopHostNavigationBridge implements HostNavigationBridge {
  @override
  void openHome() {}

  @override
  void openChat() {}

  @override
  void openFlow() {}

  @override
  void openProfile() {}

  @override
  void openUserSearch({String? query}) {}
}

/// Executes registered host commands through [HostNavigationBridge].
class HostActions {
  HostActions({
    HostNavigationBridge? bridge,
    CommandRegistry? registry,
  })  : _bridge = bridge ?? NoopHostNavigationBridge(),
        _registry = registry ?? CommandRegistry();

  final HostNavigationBridge _bridge;
  final CommandRegistry _registry;

  HostNavigationBridge get bridge => _bridge;

  Future<HostActionResult> execute(
    HostCommandId id, {
    String? searchQuery,
  }) async {
    final command = _registry.byId(id);
    if (command == null) {
      return HostActionResult.fail(
        commandId: id,
        commandCode: id.name,
        error: 'Commande non enregistrée',
      );
    }

    try {
      switch (id) {
        case HostCommandId.openHome:
          _bridge.openHome();
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'home',
            message: 'J\'ouvre Home.',
          );
        case HostCommandId.openChat:
          _bridge.openChat();
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'chat',
            message: 'J\'ouvre Chat.',
          );
        case HostCommandId.openFlow:
          _bridge.openFlow();
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'flow',
            message: 'J\'ouvre Flow.',
          );
        case HostCommandId.openProfile:
          _bridge.openProfile();
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'profile',
            message: 'J\'ouvre votre profil.',
          );
        case HostCommandId.searchUser:
          _bridge.openUserSearch(query: searchQuery);
          return HostActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'user_search',
            message: 'J\'ouvre la recherche utilisateur.',
          );
        case HostCommandId.unknown:
          return HostActionResult.fail(
            commandId: id,
            commandCode: command.code,
            error: 'Commande inconnue',
          );
      }
    } catch (e) {
      return HostActionResult.fail(
        commandId: id,
        commandCode: command.code,
        error: e.toString(),
      );
    }
  }
}
