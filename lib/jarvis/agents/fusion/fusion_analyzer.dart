/// Post-Fusion / in-session analysis on authorized information only.
class FusionAnalyzer {
  FusionAnalysisResult summarize({
    String? title,
    List<String>? authorizedHighlights,
  }) {
    final name = (title == null || title.isEmpty) ? 'cette Fusion' : '« $title »';
    final highlights = authorizedHighlights ??
        const [
          'Objectifs rappelés en ouverture',
          'Échanges principaux notés',
          'Prochaines étapes suggérées',
        ];

    return FusionAnalysisResult(
      title: title,
      highlights: highlights,
      message:
          'Fusion Analyzer : résumé de $name — '
          '${highlights.join(' · ')}. '
          'Basé uniquement sur les informations autorisées de la session '
          '(pas de messages privés hors Fusion).',
    );
  }

  FusionAnalysisResult assistAfter({String? title}) {
    final name = (title == null || title.isEmpty) ? 'la Fusion' : '« $title »';
    return FusionAnalysisResult(
      title: title,
      highlights: const ['Partager le résumé', 'Planifier une suite'],
      message:
          'Aide post-Fusion pour $name : je peux préparer un résumé public, '
          'des notes d\'action, ou une relance — sans exposer de données privées.',
    );
  }
}

class FusionAnalysisResult {
  const FusionAnalysisResult({
    required this.message,
    required this.highlights,
    this.title,
  });

  final String? title;
  final List<String> highlights;
  final String message;
}
