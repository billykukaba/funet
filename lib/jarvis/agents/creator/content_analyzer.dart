import 'package:funet/jarvis/agents/creator/creator_context.dart';

/// Lightweight analysis of text / publication / description (foundation).
///
/// Does not call cloud models; prepares structured feedback for Creator Engine.
class ContentAnalyzer {
  ContentAnalysis analyze({
    required String rawText,
    required CreatorSituation situation,
  }) {
    final body = situation.draftExcerpt ?? _stripCommand(rawText);
    final chars = body.trim().length;
    final words = body
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;

    final notes = <String>[];
    if (chars == 0) {
      notes.add('Aucun extrait de contenu fourni — analyse structurelle seule.');
    } else {
      if (chars < 40) {
        notes.add('Texte court : ajouter un détail ou un appel à l\'action.');
      } else if (chars > 500) {
        notes.add('Texte long : envisager un résumé en accroche.');
      } else {
        notes.add('Longueur adaptée à une publication FUNET.');
      }
      if (!body.contains('?') && !body.contains('!')) {
        notes.add('Un ton plus engageant (question ou exclamation) peut aider.');
      }
    }

    notes.add('Type détecté : ${situation.contentType}.');
    notes.add('Surface : ${situation.publishSurface}.');

    return ContentAnalysis(
      contentType: situation.contentType,
      characterCount: chars,
      wordCount: words,
      notes: notes,
      summary: notes.join(' '),
    );
  }

  String _stripCommand(String text) {
    return text
        .replaceAll(
          RegExp(
            r'jarvis|analyse|analyser|mon contenu|cette description|ce texte',
            caseSensitive: false,
          ),
          ' ',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class ContentAnalysis {
  const ContentAnalysis({
    required this.contentType,
    required this.characterCount,
    required this.wordCount,
    required this.notes,
    required this.summary,
  });

  final String contentType;
  final int characterCount;
  final int wordCount;
  final List<String> notes;
  final String summary;
}
