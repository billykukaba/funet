import 'package:funet/core/models/chat_message.dart';

/// Une page de l’historique local, du plus ancien au plus récent.
///
/// [hasOlder] vient du catalogue local complet. Une page courte ne signifie
/// pas la fin : seul le début du catalogue local le confirme.
class FunetThreadPage {
  const FunetThreadPage({
    required this.messages,
    required this.hasOlder,
  });

  final List<ChatMessage> messages;
  final bool hasOlder;
}

/// Empêche deux lectures du même historique en parallèle.
class FunetOlderRequest {
  var busy = false;

  /// `null` si une lecture est déjà en cours. Une erreur laisse le verrou libre.
  Future<T?> run<T>(Future<T> Function() action) async {
    if (busy) return null;
    busy = true;
    try {
      return await action();
    } finally {
      busy = false;
    }
  }
}

/// Historique de démonstration en mémoire. Ce n’est pas un serveur.
class FunetLocalThreadSource {
  FunetLocalThreadSource({
    required this.userId,
    this.pageSize = defaultPageSize,
    DateTime? now,
    List<ChatMessage>? messages,
    this.failOlder = false,
  }) : catalog = List<ChatMessage>.unmodifiable(
          messages ??
              demonstrationCatalog(
                userId,
                now: now ?? DateTime.now(),
              ),
        );

  static const defaultPageSize = 8;

  final String userId;
  final int pageSize;
  final bool failOlder;

  /// Ordre chronologique, identifiants stables.
  final List<ChatMessage> catalog;

  bool contains(String id) => catalog.any((message) => message.id == id);

  FunetThreadPage newest() {
    if (catalog.isEmpty) {
      return const FunetThreadPage(messages: [], hasOlder: false);
    }
    if (catalog.length <= pageSize) {
      return FunetThreadPage(
        messages: List<ChatMessage>.unmodifiable(catalog),
        hasOlder: false,
      );
    }
    return FunetThreadPage(
      messages: List<ChatMessage>.unmodifiable(
        catalog.sublist(catalog.length - pageSize),
      ),
      hasOlder: true,
    );
  }

  /// Messages strictement plus anciens que [beforeId], sans l’inclure.
  FunetThreadPage olderThan(String beforeId) {
    if (failOlder) {
      throw StateError('lecture locale interrompue');
    }
    final index = catalog.indexWhere((message) => message.id == beforeId);
    if (index < 0) {
      throw StateError('message inconnu');
    }
    if (index == 0) {
      return const FunetThreadPage(messages: [], hasOlder: false);
    }
    final start = index - pageSize < 0 ? 0 : index - pageSize;
    return FunetThreadPage(
      messages: List<ChatMessage>.unmodifiable(catalog.sublist(start, index)),
      hasOlder: start > 0,
    );
  }

  /// Les trois derniers messages reprennent le fil déjà affiché par
  /// [ChatMockData.threadFor]. Le reste est un historique local plus ancien.
  static List<ChatMessage> demonstrationCatalog(
    String userId, {
    required DateTime now,
  }) {
    const lines = <String>[
      'On reprend ici les messages plus anciens de cette conversation.',
      'Je t’envoie le lien du Flow quand il est prêt.',
      'D’accord, je le regarde ce soir.',
      'Le son de ta vidéo est bien plus clair.',
      'Merci. Je garde le même cadrage.',
      'Tu seras là pour la prochaine session ?',
      'Oui. Je préviens si je suis en retard.',
      'Parfait. On reste sur le thème sombre.',
      'J’ai noté les deux points à corriger.',
      'Le premier est juste un espacement.',
      'Le second concerne la lecture des anciens messages.',
      'On vérifie ensemble après.',
      'Je laisse le message tel quel, sans le réécrire.',
      'Reçu. Je réponds dès que je suis libre.',
      'À tout à l’heure.',
      'Je remonte encore un peu dans la discussion.',
    ];
    final older = <ChatMessage>[
      for (var i = 0; i < lines.length; i++)
        ChatMessage(
          id: '$userId-h${i.toString().padLeft(2, '0')}',
          text: lines[i],
          isMine: i.isOdd,
          sentAt: now.subtract(Duration(hours: 6 + (lines.length - i) * 5)),
        ),
    ];
    return [
      ...older,
      ChatMessage(
        id: '$userId-m1',
        text: 'Salut ! Tu es dispo pour Fusion ce soir ?',
        isMine: false,
        sentAt: now.subtract(const Duration(hours: 3)),
      ),
      ChatMessage(
        id: '$userId-m2',
        text: 'Oui, je serai là 👍',
        isMine: true,
        sentAt: now.subtract(const Duration(hours: 2, minutes: 45)),
      ),
      ChatMessage(
        id: '$userId-m3',
        text: 'Parfait, on se retrouve en live.',
        isMine: false,
        sentAt: now.subtract(const Duration(minutes: 20)),
      ),
    ];
  }
}
