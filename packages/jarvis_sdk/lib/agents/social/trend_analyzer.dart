/// Public-only trend signals (foundation snapshot — no private data).
class TrendAnalyzer {
  /// Built-in public catalog for foundation / tests (not user PII).
  static const List<PublicTrendTopic> defaultPublicTopics = [
    PublicTrendTopic(
      title: 'Création Flow courte',
      category: 'création',
      heat: 0.92,
    ),
    PublicTrendTopic(
      title: 'Fusion apprentissage',
      category: 'fusion',
      heat: 0.81,
    ),
    PublicTrendTopic(
      title: 'Découvertes locales',
      category: 'explore',
      heat: 0.74,
    ),
  ];

  TrendAnalysisResult analyzePopular({
    List<PublicTrendTopic>? topics,
  }) {
    final list = topics ?? defaultPublicTopics;
    final sorted = [...list]..sort((a, b) => b.heat.compareTo(a.heat));
    final top = sorted.take(3).map((t) => t.title).join(', ');
    return TrendAnalysisResult(
      topics: sorted,
      message:
          'Sujets populaires aujourd\'hui (public FUNET) : $top. '
          'Ces signaux sont publics et ne reposent sur aucune donnée privée.',
    );
  }

  TrendAnalysisResult analyzeTrendNamed(String query) {
    final n = query.toLowerCase();
    final match = defaultPublicTopics.where((t) {
      return n.contains(t.title.toLowerCase()) ||
          n.contains(t.category) ||
          n.contains('tendance');
    }).toList();

    final focus = match.isNotEmpty ? match.first : defaultPublicTopics.first;
    return TrendAnalysisResult(
      topics: [focus],
      message:
          'Trend Analyzer : « ${focus.title} » est actif dans la catégorie '
          '${focus.category} (indice ${focus.heat.toStringAsFixed(2)}). '
          'Analyse limitée aux tendances publiques FUNET.',
    );
  }
}

class PublicTrendTopic {
  const PublicTrendTopic({
    required this.title,
    required this.category,
    required this.heat,
  });

  final String title;
  final String category;

  /// 0..1 public heat score (mock / authorized feed later).
  final double heat;
}

class TrendAnalysisResult {
  const TrendAnalysisResult({
    required this.topics,
    required this.message,
  });

  final List<PublicTrendTopic> topics;
  final String message;
}
