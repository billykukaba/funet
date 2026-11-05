/// Discover session snapshot for JARVIS Core `discover_action` (no Flutter UI).
///
/// Mirrors Core [DiscoverSessionSnapshot]. Session context only — not Memory.
class DiscoverSessionContext {
  const DiscoverSessionContext({
    this.surface = 'discover',
    this.section = 'trends',
    this.userId = 'local',
    this.contentId,
    this.publicationId,
    this.authorId,
    this.trendId,
    this.topicTitle,
    this.category,
    this.filters = const [],
    this.searchQuery,
    this.activeAuthor,
    this.activeRanking,
    this.rankingPeriod,
    this.language = 'FR',
    this.caption = '',
    this.contentType = 'publication',
    this.preferences = const {},
    this.allowedCategories = const [],
    this.blockedCategories = const [],
    this.recentTopics = const [],
    this.conversationContextId,
    this.jarvisEnabled = true,
    this.metadata = const {},
  });

  final String surface;
  final String section;
  final String userId;
  final String? contentId;
  final String? publicationId;
  final String? authorId;
  final String? trendId;
  final String? topicTitle;
  final String? category;
  final List<String> filters;
  final String? searchQuery;
  final String? activeAuthor;
  final String? activeRanking;
  final String? rankingPeriod;
  final String language;
  final String caption;
  final String contentType;
  final Map<String, dynamic> preferences;
  final List<String> allowedCategories;
  final List<String> blockedCategories;
  final List<String> recentTopics;
  final String? conversationContextId;
  final bool jarvisEnabled;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toCorePayload() => {
        'surface': surface,
        'section': section,
        'user_id': userId,
        if (contentId != null) 'content_id': contentId,
        if (publicationId != null) 'publication_id': publicationId,
        if (authorId != null) 'author_id': authorId,
        if (trendId != null) 'trend_id': trendId,
        if (topicTitle != null) 'topic_title': topicTitle,
        if (category != null) 'category': category,
        'filters': filters,
        if (searchQuery != null) 'search_query': searchQuery,
        if (activeAuthor != null) 'active_author': activeAuthor,
        if (activeRanking != null) 'active_ranking': activeRanking,
        if (rankingPeriod != null) 'ranking_period': rankingPeriod,
        'language': language,
        'caption': caption,
        'content_type': contentType,
        'preferences': preferences,
        'allowed_categories': allowedCategories,
        'blocked_categories': blockedCategories,
        'recent_topics': recentTopics,
        if (conversationContextId != null)
          'conversation_context_id': conversationContextId,
        'jarvis_enabled': jarvisEnabled,
        'metadata': metadata,
      };
}
