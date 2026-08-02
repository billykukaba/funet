import 'package:funet/jarvis/agents/creator/creator_context.dart';

/// Creative help: ideas, text improvement, creator advice (foundation).
class ContentAssistant {
  ContentAssistResult suggestIdea(CreatorSituation situation) {
    final surface = situation.publishSurface;
    final idea = switch (situation.contentType) {
      'flow' =>
        'Montre un moment réel de ton quotidien en 15–30 s, avec une accroche claire dès la première seconde.',
      'fusion' =>
        'Propose un sujet Fusion utile (apprentissage, projet, débat) et une question d\'ouverture pour les participants.',
      'description' =>
        'Écris une description en 1 phrase d\'accroche + 1 bénéfice pour le lecteur.',
      _ =>
        'Partage une réussite récente, une leçon apprise, ou une question ouverte à ta communauté FUNET.',
    };

    return ContentAssistResult(
      kind: ContentAssistKind.idea,
      message:
          'Voici une idée de publication ($surface) : $idea',
      suggestion: idea,
    );
  }

  ContentAssistResult improveText({
    required String rawText,
    required CreatorSituation situation,
  }) {
    final source = situation.draftExcerpt ?? _extractPayload(rawText);
    if (source.isEmpty) {
      return ContentAssistResult(
        kind: ContentAssistKind.improve,
        message:
            'Content Assistant prêt. '
            'Envoie la description à améliorer (ou ouvre le composer FUNET) '
            'et je proposerai une version plus claire.',
        suggestion:
            'Accroche courte. Détail utile. Appel à l\'action simple.',
      );
    }

    final improved = _polish(source);
    return ContentAssistResult(
      kind: ContentAssistKind.improve,
      message: 'Voici une version améliorée : $improved',
      suggestion: improved,
    );
  }

  ContentAssistResult advise(CreatorSituation situation) {
    final advice =
        'Garde un message clair, un visuel net, et une intention '
        '(informer, inspirer ou engager). Surface : ${situation.publishSurface}.';
    return ContentAssistResult(
      kind: ContentAssistKind.advise,
      message: advice,
      suggestion: advice,
    );
  }

  String _extractPayload(String text) {
    final cleaned = text
        .replaceAll(
          RegExp(
            r'jarvis|améliore|ameliorer|améliore cette description|'
            r'ameliorer cette description|cette description|ce texte',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned;
  }

  String _polish(String source) {
    var t = source.trim();
    if (t.isEmpty) return t;
    if (!t.endsWith('.') && !t.endsWith('!') && !t.endsWith('?')) {
      t = '$t.';
    }
    if (t.length > 1) {
      t = '${t[0].toUpperCase()}${t.substring(1)}';
    }
    return t;
  }
}

enum ContentAssistKind { idea, improve, advise }

class ContentAssistResult {
  const ContentAssistResult({
    required this.kind,
    required this.message,
    required this.suggestion,
  });

  final ContentAssistKind kind;
  final String message;
  final String suggestion;
}
