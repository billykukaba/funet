/// Identifiants de commandes host (stubs compilables).
enum HostCommandId {
  openHome,
  openChat,
  openFlow,
  openProfile,
  searchUser,
  unknown,
}

class HostCommand {
  const HostCommand({
    required this.id,
    required this.code,
    this.query,
  });

  final HostCommandId id;
  final String code;
  final String? query;
}

class CommandRegistry {
  CommandRegistry();

  HostCommand? byId(HostCommandId id) {
    return HostCommand(id: id, code: id.name);
  }

  HostCommand? matchUtterance(String utterance) => null;
}
