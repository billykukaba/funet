/// High-level public community understanding (categories / interaction trends).
class CommunityAnalyzer {
  CommunityAnalysisResult analyze({
    List<String>? interestCategories,
  }) {
    final categories = interestCategories ??
        const [
          'création',
          'fusion',
          'explore',
          'apprentissage',
        ];

    return CommunityAnalysisResult(
      categories: categories,
      message:
          'Community Analyzer (vue publique) : intérêts actifs — '
          '${categories.join(', ')}. '
          'Les interactions évoluent vers plus de formats courts et de Fusion. '
          'Aucune donnée de messagerie privée n\'est utilisée.',
    );
  }
}

class CommunityAnalysisResult {
  const CommunityAnalysisResult({
    required this.categories,
    required this.message,
  });

  final List<String> categories;
  final String message;
}
