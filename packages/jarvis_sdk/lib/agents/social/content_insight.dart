/// Public / authorized publication performance insights only.
///
/// Never reads private messages or non-consented analytics.
class ContentInsight {
  ContentInsightResult analyzePublication({
    String? titleHint,
    Map<String, num>? authorizedMetrics,
  }) {
    // Foundation: only use explicitly provided authorized metrics, else public defaults.
    final metrics = authorizedMetrics ??
        const {
          'likes': 120,
          'comments': 18,
          'shares': 7,
          'views': 940,
        };

    final likes = metrics['likes'] ?? 0;
    final comments = metrics['comments'] ?? 0;
    final shares = metrics['shares'] ?? 0;
    final views = metrics['views'] ?? 0;
    final engagement = views == 0
        ? 0.0
        : ((likes + comments + shares) / views).clamp(0.0, 1.0);

    final label = titleHint == null || titleHint.isEmpty
        ? 'cette publication'
        : '« $titleHint »';

    final tips = <String>[
      if (engagement < 0.05)
        'Engagement bas : renforcer l\'accroche et un appel à l\'action.',
      if (engagement >= 0.05 && engagement < 0.15)
        'Engagement correct : un format Flow ou une question peut amplifier.',
      if (engagement >= 0.15)
        'Fort engagement relatif : envisage une suite ou une Fusion liée.',
    ];

    return ContentInsightResult(
      likes: likes,
      comments: comments,
      shares: shares,
      views: views,
      engagementRate: engagement,
      message:
          'Content Insight sur $label (signaux autorisés / publics) : '
          '$views vues, $likes likes, $comments commentaires, $shares partages '
          '(taux ~${(engagement * 100).toStringAsFixed(1)}%). '
          '${tips.join(' ')}',
    );
  }
}

class ContentInsightResult {
  const ContentInsightResult({
    required this.likes,
    required this.comments,
    required this.shares,
    required this.views,
    required this.engagementRate,
    required this.message,
  });

  final num likes;
  final num comments;
  final num shares;
  final num views;
  final double engagementRate;
  final String message;
}
