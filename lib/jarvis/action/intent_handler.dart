import 'package:funet/jarvis/action/command_registry.dart';

/// Phrase → FUNET command intent (rule-based, extensible — no heavy AI).
class IntentHandler {
  IntentHandler({CommandRegistry? registry})
      : _registry = registry ?? CommandRegistry();

  final CommandRegistry _registry;

  CommandRegistry get registry => _registry;

  /// Parses a user utterance into a registered command, or null if unknown.
  FunetCommand? parse(String utterance) {
    final n = _normalize(utterance);
    if (n.isEmpty) return null;

    final id = _matchCommandId(n);
    if (id == null) return null;
    return _registry.byId(id);
  }

  FunetCommandId? parseId(String utterance) => parse(utterance)?.id;

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  FunetCommandId? _matchCommandId(String n) {
    if (_matchesHome(n)) return FunetCommandId.openHome;
    if (_matchesChat(n)) return FunetCommandId.openChat;
    if (_matchesFlow(n)) return FunetCommandId.openFlow;
    if (_matchesProfile(n)) return FunetCommandId.openProfile;
    if (_matchesSearchUser(n)) return FunetCommandId.searchUser;
    return null;
  }

  bool _matchesHome(String n) {
    return n.contains('ouvre home') ||
        n.contains('ouvrir home') ||
        n.contains('ouvre l accueil') ||
        n.contains('ouvre accueil') ||
        n.contains('va sur home') ||
        n.contains('page home');
  }

  bool _matchesChat(String n) {
    return n.contains('ouvre chat') ||
        n.contains('ouvrir chat') ||
        n.contains('ouvre le chat') ||
        n.contains('va sur chat') ||
        n.contains('page chat');
  }

  bool _matchesFlow(String n) {
    return n.contains('ouvre flow') ||
        n.contains('ouvrir flow') ||
        n.contains('ouvre le flow') ||
        n.contains('va sur flow') ||
        n.contains('page flow');
  }

  bool _matchesProfile(String n) {
    return n.contains('ouvre mon profil') ||
        n.contains('ouvrir mon profil') ||
        n.contains('ouvre le profil') ||
        n.contains('ouvre profil') ||
        n.contains('montre moi mon profil') ||
        n.contains('montre-moi mon profil') ||
        n.contains('va sur mon profil') ||
        n.contains('page profil') ||
        n.contains('page moi');
  }

  bool _matchesSearchUser(String n) {
    return n.contains('recherche un utilisateur') ||
        n.contains('rechercher un utilisateur') ||
        n.contains('cherche un utilisateur') ||
        n.contains('chercher un utilisateur') ||
        n.contains('recherche utilisateur') ||
        n.contains('ouvre la recherche') ||
        n.contains('ouvre recherche');
  }
}
