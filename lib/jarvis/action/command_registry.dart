/// Identifiers for FUNET commands Jarvis can execute.
enum FunetCommandId {
  openHome,
  openChat,
  openFlow,
  openProfile,
  searchUser,
}

/// Registered command metadata (extend by adding entries to the registry).
class FunetCommand {
  const FunetCommand({
    required this.id,
    required this.code,
    required this.description,
  });

  final FunetCommandId id;

  /// Stable code used in logs / APIs (e.g. OPEN_HOME).
  final String code;

  final String description;
}

/// Registry of available FUNET commands — add new commands here later.
class CommandRegistry {
  CommandRegistry({Map<FunetCommandId, FunetCommand>? seed})
      : _commands = Map<FunetCommandId, FunetCommand>.unmodifiable(
          seed ?? defaultCommands,
        );

  final Map<FunetCommandId, FunetCommand> _commands;

  static const Map<FunetCommandId, FunetCommand> defaultCommands = {
    FunetCommandId.openHome: FunetCommand(
      id: FunetCommandId.openHome,
      code: 'OPEN_HOME',
      description: 'Ouvre l\'onglet Home FUNET',
    ),
    FunetCommandId.openChat: FunetCommand(
      id: FunetCommandId.openChat,
      code: 'OPEN_CHAT',
      description: 'Ouvre l\'onglet Chat FUNET',
    ),
    FunetCommandId.openFlow: FunetCommand(
      id: FunetCommandId.openFlow,
      code: 'OPEN_FLOW',
      description: 'Ouvre l\'onglet Flow FUNET',
    ),
    FunetCommandId.openProfile: FunetCommand(
      id: FunetCommandId.openProfile,
      code: 'OPEN_PROFILE',
      description: 'Ouvre la page Moi / Profil',
    ),
    FunetCommandId.searchUser: FunetCommand(
      id: FunetCommandId.searchUser,
      code: 'SEARCH_USER',
      description: 'Ouvre la recherche utilisateur',
    ),
  };

  FunetCommand? byId(FunetCommandId id) => _commands[id];

  FunetCommand? byCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final command in _commands.values) {
      if (command.code == normalized) return command;
    }
    return null;
  }

  List<FunetCommand> get all => List.unmodifiable(_commands.values);

  bool contains(FunetCommandId id) => _commands.containsKey(id);
}
