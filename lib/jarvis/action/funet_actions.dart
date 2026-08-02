import 'package:funet/jarvis/action/command_registry.dart';

/// Result of a single FUNET action execution.
class FunetActionResult {
  const FunetActionResult({
    required this.success,
    required this.commandId,
    required this.commandCode,
    this.message = '',
    this.targetPage,
    this.error,
  });

  final bool success;
  final FunetCommandId commandId;
  final String commandCode;
  final String message;

  /// Human-readable page / surface opened (for tests & TTS).
  final String? targetPage;
  final String? error;

  factory FunetActionResult.ok({
    required FunetCommandId commandId,
    required String commandCode,
    required String targetPage,
    String message = '',
  }) {
    return FunetActionResult(
      success: true,
      commandId: commandId,
      commandCode: commandCode,
      targetPage: targetPage,
      message: message.isEmpty ? 'Ouverture de $targetPage.' : message,
    );
  }

  factory FunetActionResult.fail({
    required FunetCommandId commandId,
    required String commandCode,
    required String error,
  }) {
    return FunetActionResult(
      success: false,
      commandId: commandId,
      commandCode: commandCode,
      error: error,
      message: error,
    );
  }
}

/// Contract to drive FUNET navigation without coupling to widgets in tests.
abstract class FunetNavigationBridge {
  void openHome();
  void openChat();
  void openFlow();
  void openProfile();
  void openUserSearch({String? query});
}

/// In-memory bridge for unit tests — records opened surfaces.
class RecordingFunetNavigationBridge implements FunetNavigationBridge {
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
class NoopFunetNavigationBridge implements FunetNavigationBridge {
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

/// FUNET action connectors — Home, Chat, Flow, Profile, user search.
class FunetActions {
  FunetActions({
    FunetNavigationBridge? bridge,
    CommandRegistry? registry,
  })  : _bridge = bridge ?? NoopFunetNavigationBridge(),
        _registry = registry ?? CommandRegistry();

  final FunetNavigationBridge _bridge;
  final CommandRegistry _registry;

  FunetNavigationBridge get bridge => _bridge;

  Future<FunetActionResult> execute(
    FunetCommandId id, {
    String? searchQuery,
  }) async {
    final command = _registry.byId(id);
    if (command == null) {
      return FunetActionResult.fail(
        commandId: id,
        commandCode: id.name,
        error: 'Commande non enregistrée',
      );
    }

    try {
      switch (id) {
        case FunetCommandId.openHome:
          _bridge.openHome();
          return FunetActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'home',
            message: 'J\'ouvre Home.',
          );
        case FunetCommandId.openChat:
          _bridge.openChat();
          return FunetActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'chat',
            message: 'J\'ouvre Chat.',
          );
        case FunetCommandId.openFlow:
          _bridge.openFlow();
          return FunetActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'flow',
            message: 'J\'ouvre Flow.',
          );
        case FunetCommandId.openProfile:
          _bridge.openProfile();
          return FunetActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'profile',
            message: 'J\'ouvre votre profil.',
          );
        case FunetCommandId.searchUser:
          _bridge.openUserSearch(query: searchQuery);
          return FunetActionResult.ok(
            commandId: id,
            commandCode: command.code,
            targetPage: 'user_search',
            message: 'J\'ouvre la recherche utilisateur.',
          );
      }
    } catch (e) {
      return FunetActionResult.fail(
        commandId: id,
        commandCode: command.code,
        error: e.toString(),
      );
    }
  }
}
