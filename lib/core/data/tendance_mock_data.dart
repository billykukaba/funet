/// Données mock Tendance — **publications FUNET en tendance uniquement**.
///
/// - Aucune agrégation de plateformes tierces (YouTube, TikTok, etc.).
/// - Pas de sync backend : jeu de données local pour l’UI.
/// - Les URLs `picsum` / `pravatar` sont des placeholders média, pas des posts
///   externes agrégés.
///
/// Navigation produit actuelle : onglet **Découvrir** ([DiscoverPage]).
/// [TendanceEmbeddedView] / [HomeSubFeatureBar] existent mais ne sont plus
/// branchés sur [HomePage] (hub secondaire non réintroduit automatiquement).
library;

enum TendancePeriod {
  now,
  today,
  week,
  month,
  custom,
}

enum TendanceGeoScope {
  forYou,
  city,
  country,
  continent,
  world,
}

enum TendanceCategory {
  all,
  news,
  tech,
  music,
  sport,
  education,
  entrepreneurship,
  entertainment,
  science,
  art,
  games,
  live,
  events,
}

enum TendanceMomentum {
  rising,
  stable,
  fresh,
  strongRise,
  falling,
}

enum TendanceDetailFilter {
  popular,
  recent,
  videos,
  photos,
  fuwrite,
  lives,
  accounts,
}

enum TendancePublicationType {
  video,
  photo,
  fuwrite,
  live,
  account,
}

class TendanceTopic {
  const TendanceTopic({
    required this.id,
    required this.rank,
    required this.title,
    required this.category,
    required this.publicationsLabel,
    required this.momentum,
    required this.summary,
    required this.context,
    required this.volumeLabel,
    this.subtitle,
    this.locationHint,
    this.mediaUrl,
    this.changePercent,
    this.isSensitive = false,
    this.isUnverified = false,
    this.sparkline = const [],
    this.languages = const ['FR'],
    this.recommendationReason,
    this.whyReasons = const [],
  });

  final String id;
  final int rank;
  final String title;
  final TendanceCategory category;
  final String publicationsLabel;
  final TendanceMomentum momentum;
  final String summary;
  final String context;
  final String volumeLabel;
  final String? subtitle;
  final String? locationHint;
  final String? mediaUrl;
  final int? changePercent;
  final bool isSensitive;
  final bool isUnverified;
  final List<double> sparkline;
  final List<String> languages;
  final String? recommendationReason;
  final List<String> whyReasons;
}

class TendancePublication {
  const TendancePublication({
    required this.id,
    required this.topicId,
    required this.type,
    required this.authorName,
    required this.authorUsername,
    required this.caption,
    required this.engagementLabel,
    this.mediaUrl,
    this.avatarUrl,
    this.rankBadge,
    this.subjectBadge,
    this.recommendationReason,
    this.language = 'FR',
    this.durationLabel,
  });

  final String id;
  final String topicId;
  final TendancePublicationType type;
  final String authorName;
  final String authorUsername;
  final String caption;
  final String engagementLabel;
  final String? mediaUrl;
  final String? avatarUrl;
  final int? rankBadge;
  final String? subjectBadge;
  final String? recommendationReason;
  final String language;

  /// Durée affichée sur le média (vidéo / live), ex. `05:42`.
  final String? durationLabel;
}

class TendanceCreatorCard {
  const TendanceCreatorCard({
    required this.displayName,
    required this.username,
    required this.domain,
    required this.growthLabel,
    required this.avatarUrl,
    required this.previewUrl,
  });

  final String displayName;
  final String username;
  final String domain;
  final String growthLabel;
  final String avatarUrl;
  final String previewUrl;
}

class TendanceLiveCard {
  const TendanceLiveCard({
    required this.title,
    required this.creator,
    required this.viewersLabel,
    required this.thumbUrl,
    required this.language,
    this.isFusionLive = false,
    this.hasSubtitles = false,
    this.topicId,
  });

  final String title;
  final String creator;
  final String viewersLabel;
  final String thumbUrl;
  final String language;
  final bool isFusionLive;
  final bool hasSubtitles;
  final String? topicId;
}

class TendanceEventCard {
  const TendanceEventCard({
    required this.title,
    required this.whenLabel,
    required this.placeLabel,
    required this.creator,
    required this.interestedLabel,
    required this.mediaUrl,
  });

  final String title;
  final String whenLabel;
  final String placeLabel;
  final String creator;
  final String interestedLabel;
  final String mediaUrl;
}

class TendanceOmniSummary {
  const TendanceOmniSummary({
    required this.facts,
    required this.opinions,
    required this.unverified,
  });

  final List<String> facts;
  final List<String> opinions;
  final List<String> unverified;
}

class TendanceLanguageGroup {
  const TendanceLanguageGroup({
    required this.code,
    required this.label,
    required this.topicIds,
    required this.countLabel,
  });

  final String code;
  final String label;
  final List<String> topicIds;
  final String countLabel;
}

class TendanceHistoryEntry {
  const TendanceHistoryEntry({
    required this.topicId,
    required this.title,
    required this.viewedLabel,
    this.saved = false,
  });

  final String topicId;
  final String title;
  final String viewedLabel;
  final bool saved;
}

/// État session mock (follow / hide / history) — mémoire locale uniquement.
abstract final class TendanceSessionStore {
  static final Set<String> followedTopicIds = {};
  static final Set<String> hiddenTopicIds = {};
  static final Set<String> notRecommendedTopicIds = {};
  static final Set<String> collapsedTopicIds = {};
  static final List<TendanceHistoryEntry> history = [
    const TendanceHistoryEntry(
      topicId: 't2',
      title: 'Football mondial',
      viewedLabel: 'Hier',
      saved: true,
    ),
    const TendanceHistoryEntry(
      topicId: 't3',
      title: 'Musique congolaise',
      viewedLabel: 'Il y a 2 j',
    ),
  ];

  static bool isFollowed(String id) => followedTopicIds.contains(id);
  static bool isHidden(String id) => hiddenTopicIds.contains(id);
  static bool isNotRecommended(String id) =>
      notRecommendedTopicIds.contains(id);
  static bool isCollapsed(String id) => collapsedTopicIds.contains(id);

  static void toggleFollow(String id) {
    if (followedTopicIds.contains(id)) {
      followedTopicIds.remove(id);
    } else {
      followedTopicIds.add(id);
    }
  }

  static void hide(String id) => hiddenTopicIds.add(id);

  static void stopRecommending(String id) => notRecommendedTopicIds.add(id);

  static void toggleCollapsed(String id) {
    if (collapsedTopicIds.contains(id)) {
      collapsedTopicIds.remove(id);
    } else {
      collapsedTopicIds.add(id);
    }
  }

  static void recordView(TendanceTopic topic) {
    final wasSaved = history.any((e) => e.topicId == topic.id && e.saved);
    history.removeWhere((e) => e.topicId == topic.id);
    history.insert(
      0,
      TendanceHistoryEntry(
        topicId: topic.id,
        title: topic.title,
        viewedLabel: 'À l’instant',
        saved: wasSaved,
      ),
    );
  }

  static void toggleSaved(String topicId) {
    final i = history.indexWhere((e) => e.topicId == topicId);
    if (i < 0) return;
    final e = history[i];
    history[i] = TendanceHistoryEntry(
      topicId: e.topicId,
      title: e.title,
      viewedLabel: e.viewedLabel,
      saved: !e.saved,
    );
  }
}

abstract final class TendanceMockData {
  static String periodLabel(TendancePeriod p) => switch (p) {
        TendancePeriod.now => 'Maintenant',
        TendancePeriod.today => 'Aujourd’hui',
        TendancePeriod.week => 'Cette semaine',
        TendancePeriod.month => 'Ce mois',
        TendancePeriod.custom => 'Personnalisé',
      };

  static String geoLabel(TendanceGeoScope g) => switch (g) {
        TendanceGeoScope.forYou => 'Pour vous',
        TendanceGeoScope.city => 'Ville',
        TendanceGeoScope.country => 'Pays',
        TendanceGeoScope.continent => 'Continent',
        TendanceGeoScope.world => 'Monde',
      };

  static String categoryLabel(TendanceCategory c) => switch (c) {
        TendanceCategory.all => 'Tout',
        TendanceCategory.news => 'Actualité',
        TendanceCategory.tech => 'Technologie',
        TendanceCategory.music => 'Musique',
        TendanceCategory.sport => 'Sport',
        TendanceCategory.education => 'Éducation',
        TendanceCategory.entrepreneurship => 'Entrepreneuriat',
        TendanceCategory.entertainment => 'Divertissement',
        TendanceCategory.science => 'Science',
        TendanceCategory.art => 'Art',
        TendanceCategory.games => 'Jeux',
        TendanceCategory.live => 'Live',
        TendanceCategory.events => 'Événements',
      };

  static String momentumLabel(TendanceMomentum m) => switch (m) {
        TendanceMomentum.rising => 'En hausse',
        TendanceMomentum.stable => 'Stable',
        TendanceMomentum.fresh => 'Nouveau',
        TendanceMomentum.strongRise => 'Forte progression',
        TendanceMomentum.falling => 'En baisse',
      };

  static String detailFilterLabel(TendanceDetailFilter f) => switch (f) {
        TendanceDetailFilter.popular => 'Populaires',
        TendanceDetailFilter.recent => 'Récentes',
        TendanceDetailFilter.videos => 'Vidéos',
        TendanceDetailFilter.photos => 'Photos',
        TendanceDetailFilter.fuwrite => 'Fuwrite',
        TendanceDetailFilter.lives => 'Lives',
        TendanceDetailFilter.accounts => 'Comptes',
      };

  static String publicationTypeLabel(TendancePublicationType t) => switch (t) {
        TendancePublicationType.video => 'Vidéo',
        TendancePublicationType.photo => 'Photo',
        TendancePublicationType.fuwrite => 'Fuwrite',
        TendancePublicationType.live => 'Live',
        TendancePublicationType.account => 'Compte',
      };

  static const topics = <TendanceTopic>[
    TendanceTopic(
      id: 't1',
      rank: 1,
      title: 'Intelligence artificielle en Afrique',
      category: TendanceCategory.tech,
      publicationsLabel: '18,4 k publications',
      momentum: TendanceMomentum.strongRise,
      subtitle: 'En hausse de 126 % aujourd’hui',
      mediaUrl: 'https://picsum.photos/seed/tendance1/900/500',
      changePercent: 126,
      summary:
          'Une vague de discussions sur l’adoption de l’IA dans l’éducation, '
          'la santé et l’entrepreneuriat à travers le continent.',
      context: 'Déclenché par des annonces de hubs tech à Lagos, Nairobi et '
          'Kinshasa, plus des débats sur la souveraineté des données.',
      volumeLabel: 'Volume élevé · 18,4 k',
      sparkline: [0.2, 0.28, 0.35, 0.4, 0.55, 0.7, 0.92, 1.0],
      languages: ['FR', 'EN', 'SW'],
      recommendationReason: 'Suivi car tu interagis avec la tech',
      whyReasons: [
        'Tu consultes souvent des publications Technologie',
        'Cette tendance progresse fortement dans ta région',
        'Des créateurs que tu suis en parlent',
      ],
      isUnverified: true,
    ),
    TendanceTopic(
      id: 't2',
      rank: 2,
      title: 'Football mondial',
      category: TendanceCategory.sport,
      publicationsLabel: '24,8 k publications',
      momentum: TendanceMomentum.rising,
      subtitle: 'En hausse',
      mediaUrl: 'https://picsum.photos/seed/tendance2/600/400',
      changePercent: 42,
      summary: 'Matchs, analyses et réactions fans dominent le fil sportif '
          'mondial en ce moment.',
      context: 'Pic lié aux compétitions internationales et transferts.',
      volumeLabel: 'Volume très élevé · 24,8 k',
      sparkline: [0.5, 0.48, 0.55, 0.6, 0.72, 0.8, 0.85, 0.88],
      languages: ['FR', 'EN', 'ES'],
      recommendationReason: 'Populaire près de chez toi',
      whyReasons: [
        'Tendance sportive n°2 mondiale',
        'Engagement élevé sur les Lives associés',
      ],
    ),
    TendanceTopic(
      id: 't3',
      rank: 3,
      title: 'Musique congolaise',
      category: TendanceCategory.music,
      publicationsLabel: '12,5 k publications',
      momentum: TendanceMomentum.rising,
      subtitle: 'Très actif à Kinshasa',
      locationHint: 'Kinshasa',
      mediaUrl: 'https://picsum.photos/seed/tendance3/600/400',
      changePercent: 31,
      summary: 'Nouveaux clips, lives studio et débats autour de la rumba '
          'et de la scène urbaine.',
      context: 'Pic local à Kinshasa, diffusion régionale en hausse.',
      volumeLabel: 'Volume moyen-élevé · 12,5 k',
      sparkline: [0.3, 0.35, 0.4, 0.5, 0.55, 0.65, 0.7, 0.78],
      languages: ['FR', 'LN'],
      recommendationReason: 'Actif dans ta ville',
      whyReasons: [
        'Localisation proche de Kinshasa',
        'Tu écoutes souvent de la musique',
      ],
    ),
    TendanceTopic(
      id: 't4',
      rank: 4,
      title: 'Intelligence artificielle',
      category: TendanceCategory.tech,
      publicationsLabel: '8,9 k publications',
      momentum: TendanceMomentum.stable,
      subtitle: 'Populaire dans Technologie',
      mediaUrl: 'https://picsum.photos/seed/tendance4/600/400',
      changePercent: 8,
      summary: 'Outils, démos et débats éthiques autour de l’IA générative.',
      context: 'Sujet durable, progression stable cette semaine.',
      volumeLabel: 'Volume moyen · 8,9 k',
      sparkline: [0.6, 0.62, 0.58, 0.61, 0.63, 0.64, 0.65, 0.66],
      languages: ['FR', 'EN'],
      recommendationReason: 'Lié à tes centres d’intérêt',
      whyReasons: [
        'Catégorie Technologie suivie',
        'Publications similaires aimées récemment',
      ],
    ),
    TendanceTopic(
      id: 't5',
      rank: 5,
      title: 'Festivals d’été',
      category: TendanceCategory.events,
      publicationsLabel: '6,1 k publications',
      momentum: TendanceMomentum.fresh,
      subtitle: 'Nouveau',
      mediaUrl: 'https://picsum.photos/seed/tendance5/600/400',
      changePercent: 95,
      summary: 'Annonces de line-ups, billets et scènes en plein air.',
      context: 'Nouvelle vague saisonnière, contenu encore peu vérifié.',
      volumeLabel: 'Volume émergent · 6,1 k',
      sparkline: [0.05, 0.1, 0.18, 0.3, 0.45, 0.6, 0.75, 0.9],
      languages: ['FR'],
      recommendationReason: 'Nouveau sujet en forte croissance',
      whyReasons: [
        'Tendance fraîche détectée',
        'Événements à venir dans ta région',
      ],
      isSensitive: true,
      isUnverified: true,
    ),
  ];

  static const publications = <TendancePublication>[
    TendancePublication(
      id: 'p1',
      topicId: 't1',
      type: TendancePublicationType.video,
      authorName: 'Amina K.',
      authorUsername: 'amina_tech',
      caption: 'Comment l’IA transforme les startups à Lagos',
      engagementLabel: '12,4 k',
      mediaUrl: 'https://picsum.photos/seed/tp1/640/900',
      avatarUrl: 'https://i.pravatar.cc/150?u=amina',
      rankBadge: 1,
      subjectBadge: 'Tech',
      recommendationReason: 'Créateur suivi',
      durationLabel: '05:42',
    ),
    TendancePublication(
      id: 'p2',
      topicId: 't1',
      type: TendancePublicationType.photo,
      authorName: 'FUNET Hub',
      authorUsername: 'funet_hub',
      caption: 'Open day IA — photos du campus',
      engagementLabel: '3,1 k',
      mediaUrl: 'https://picsum.photos/seed/tp2/800/800',
      avatarUrl: 'https://i.pravatar.cc/150?u=funethub',
      subjectBadge: 'Événement',
    ),
    TendancePublication(
      id: 'p3',
      topicId: 't1',
      type: TendancePublicationType.fuwrite,
      authorName: 'Dr. Okello',
      authorUsername: 'okello_ai',
      caption:
          'Souveraineté des données : 5 points pour l’Afrique francophone.',
      engagementLabel: '890',
      avatarUrl: 'https://i.pravatar.cc/150?u=okello',
      subjectBadge: 'Analyse',
      recommendationReason: 'Sujet que tu lis souvent',
    ),
    TendancePublication(
      id: 'p4',
      topicId: 't1',
      type: TendancePublicationType.live,
      authorName: 'Amina K.',
      authorUsername: 'amina_tech',
      caption: 'Débat IA & société — en direct',
      engagementLabel: '2,4 k spectateurs',
      mediaUrl: 'https://picsum.photos/seed/live1/640/360',
      avatarUrl: 'https://i.pravatar.cc/150?u=amina',
      subjectBadge: 'Live',
    ),
    TendancePublication(
      id: 'p5',
      topicId: 't1',
      type: TendancePublicationType.account,
      authorName: 'AI Africa Lab',
      authorUsername: 'aiafricalab',
      caption: 'Compte en forte progression sur ce sujet',
      engagementLabel: '+4,2 k abonnés',
      avatarUrl: 'https://i.pravatar.cc/150?u=ailab',
      subjectBadge: 'Compte',
    ),
    TendancePublication(
      id: 'p6',
      topicId: 't2',
      type: TendancePublicationType.video,
      authorName: 'FootZone',
      authorUsername: 'footzone',
      caption: 'Résumé des temps forts',
      engagementLabel: '45 k',
      mediaUrl: 'https://picsum.photos/seed/tp6/640/900',
      avatarUrl: 'https://i.pravatar.cc/150?u=foot',
      rankBadge: 2,
      subjectBadge: 'Sport',
      durationLabel: '03:18',
    ),
    TendancePublication(
      id: 'p7',
      topicId: 't2',
      type: TendancePublicationType.photo,
      authorName: 'Fans United',
      authorUsername: 'fans_u',
      caption: 'Ambiance tribunes',
      engagementLabel: '8,2 k',
      mediaUrl: 'https://picsum.photos/seed/tp7/800/800',
      avatarUrl: 'https://i.pravatar.cc/150?u=fans',
    ),
    TendancePublication(
      id: 'p8',
      topicId: 't3',
      type: TendancePublicationType.video,
      authorName: 'Leo N.',
      authorUsername: 'leo_beats',
      caption: 'Session studio rumba',
      engagementLabel: '9,8 k',
      mediaUrl: 'https://picsum.photos/seed/tp8/640/900',
      avatarUrl: 'https://i.pravatar.cc/150?u=leo',
      subjectBadge: 'Musique',
      language: 'FR',
      durationLabel: '04:05',
    ),
    TendancePublication(
      id: 'p9',
      topicId: 't3',
      type: TendancePublicationType.live,
      authorName: 'Leo N.',
      authorUsername: 'leo_beats',
      caption: 'Session studio live',
      engagementLabel: '890',
      mediaUrl: 'https://picsum.photos/seed/live2/640/360',
      avatarUrl: 'https://i.pravatar.cc/150?u=leo',
    ),
    TendancePublication(
      id: 'p10',
      topicId: 't5',
      type: TendancePublicationType.photo,
      authorName: 'Summer Fest',
      authorUsername: 'summerfest',
      caption: 'Affiche officielle 2026',
      engagementLabel: '2,1 k',
      mediaUrl: 'https://picsum.photos/seed/tp10/800/800',
      avatarUrl: 'https://i.pravatar.cc/150?u=fest',
      recommendationReason: 'Nouveau',
    ),
  ];

  static const immersiveVideos = <TendancePublication>[
    TendancePublication(
      id: 'iv1',
      topicId: 't1',
      type: TendancePublicationType.video,
      authorName: 'Amina K.',
      authorUsername: 'amina_tech',
      caption: 'IA en Afrique — épisode 1',
      engagementLabel: '12,4 k',
      mediaUrl: 'https://picsum.photos/seed/iv1/720/1280',
      avatarUrl: 'https://i.pravatar.cc/150?u=amina',
      durationLabel: '08:12',
    ),
    TendancePublication(
      id: 'iv2',
      topicId: 't1',
      type: TendancePublicationType.video,
      authorName: 'FUNET Hub',
      authorUsername: 'funet_hub',
      caption: 'Demo campus IA',
      engagementLabel: '5,6 k',
      mediaUrl: 'https://picsum.photos/seed/iv2/720/1280',
      avatarUrl: 'https://i.pravatar.cc/150?u=funethub',
      durationLabel: '02:47',
    ),
    TendancePublication(
      id: 'iv3',
      topicId: 't1',
      type: TendancePublicationType.video,
      authorName: 'Tech Pulse',
      authorUsername: 'techpulse',
      caption: 'Réactions experts',
      engagementLabel: '3,3 k',
      mediaUrl: 'https://picsum.photos/seed/iv3/720/1280',
      avatarUrl: 'https://i.pravatar.cc/150?u=pulse',
      durationLabel: '06:01',
    ),
  ];

  static const creators = <TendanceCreatorCard>[
    TendanceCreatorCard(
      displayName: 'Amina K.',
      username: 'amina_tech',
      domain: 'Technologie',
      growthLabel: '+38 % cette semaine',
      avatarUrl: 'https://i.pravatar.cc/150?u=amina',
      previewUrl: 'https://picsum.photos/seed/crea1/400/500',
    ),
    TendanceCreatorCard(
      displayName: 'Leo N.',
      username: 'leo_beats',
      domain: 'Musique',
      growthLabel: '+22 % aujourd’hui',
      avatarUrl: 'https://i.pravatar.cc/150?u=leo',
      previewUrl: 'https://picsum.photos/seed/crea2/400/500',
    ),
    TendanceCreatorCard(
      displayName: 'Sara M.',
      username: 'sara_edu',
      domain: 'Éducation',
      growthLabel: '+15 %',
      avatarUrl: 'https://i.pravatar.cc/150?u=sara',
      previewUrl: 'https://picsum.photos/seed/crea3/400/500',
    ),
  ];

  static const lives = <TendanceLiveCard>[
    TendanceLiveCard(
      title: 'Débat IA & société',
      creator: '@amina_tech',
      viewersLabel: '2,4 k',
      thumbUrl: 'https://picsum.photos/seed/live1/640/360',
      language: 'FR',
      hasSubtitles: true,
      topicId: 't1',
    ),
    TendanceLiveCard(
      title: 'Session studio live',
      creator: '@leo_beats',
      viewersLabel: '890',
      thumbUrl: 'https://picsum.photos/seed/live2/640/360',
      language: 'FR',
      isFusionLive: true,
      topicId: 't3',
    ),
  ];

  static const events = <TendanceEventCard>[
    TendanceEventCard(
      title: 'Open Day FUNET',
      whenLabel: 'Sam 20:00',
      placeLabel: 'En ligne',
      creator: '@funet_hub',
      interestedLabel: '1,2 k intéressés',
      mediaUrl: 'https://picsum.photos/seed/evt1/640/360',
    ),
    TendanceEventCard(
      title: 'Concert rooftop',
      whenLabel: 'Dim 18:30',
      placeLabel: 'Kinshasa',
      creator: '@leo_beats',
      interestedLabel: '640 intéressés',
      mediaUrl: 'https://picsum.photos/seed/evt2/640/360',
    ),
  ];

  static const languageGroups = <TendanceLanguageGroup>[
    TendanceLanguageGroup(
      code: 'FR',
      label: 'Français',
      topicIds: ['t1', 't3', 't5'],
      countLabel: '3 tendances',
    ),
    TendanceLanguageGroup(
      code: 'EN',
      label: 'English',
      topicIds: ['t1', 't2', 't4'],
      countLabel: '3 tendances',
    ),
    TendanceLanguageGroup(
      code: 'ES',
      label: 'Español',
      topicIds: ['t2'],
      countLabel: '1 tendance',
    ),
  ];

  static TendanceOmniSummary omniSummaryFor(String topicId) {
    return switch (topicId) {
      't1' => const TendanceOmniSummary(
          facts: [
            'Plus de 18 k publications liées à l’IA en Afrique aujourd’hui',
            'Pics d’activité à Lagos, Nairobi et Kinshasa',
          ],
          opinions: [
            'Certains créateurs voient l’IA comme un levier d’emploi',
            'D’autres alertent sur la dépendance aux plateformes étrangères',
          ],
          unverified: [
            'Rumeurs d’un fonds continental — sources non confirmées',
          ],
        ),
      _ => const TendanceOmniSummary(
          facts: [
            'Volume de publications en hausse sur 24 h',
            'Engagement concentré sur vidéos et lives',
          ],
          opinions: [
            'Les réactions restent polarisées selon les communautés',
          ],
          unverified: [
            'Certaines affirmations circulent sans source claire',
          ],
        ),
    };
  }

  static TendanceTopic? topicById(String id) {
    for (final t in topics) {
      if (t.id == id) return t;
    }
    return null;
  }

  static List<TendanceTopic> filteredTopics({
    required TendanceCategory category,
    TendancePeriod period = TendancePeriod.now,
    TendanceGeoScope geo = TendanceGeoScope.world,
  }) {
    var base = category == TendanceCategory.all
        ? List<TendanceTopic>.from(topics)
        : topics.where((t) => t.category == category).toList();

    base = base
        .where(
          (t) =>
              !TendanceSessionStore.isHidden(t.id) &&
              !TendanceSessionStore.isNotRecommended(t.id),
        )
        .toList();

    // Géoscope mock : local (ville/pays) privilégie les topics avec locationHint.
    if (geo == TendanceGeoScope.city || geo == TendanceGeoScope.country) {
      final local = base.where((t) => t.locationHint != null).toList();
      if (local.isNotEmpty) base = local;
    } else if (geo == TendanceGeoScope.forYou) {
      base = [...base]..sort((a, b) {
          final ar = a.recommendationReason != null ? 0 : 1;
          final br = b.recommendationReason != null ? 0 : 1;
          return ar.compareTo(br);
        });
    }

    // Période mock : réordonne / tronque selon momentum & changePercent.
    switch (period) {
      case TendancePeriod.now:
        base = [...base]..sort((a, b) {
            final am = a.momentum.index;
            final bm = b.momentum.index;
            if (am != bm) return bm.compareTo(am);
            return (b.changePercent ?? 0).compareTo(a.changePercent ?? 0);
          });
      case TendancePeriod.today:
        base = base
            .where(
              (t) =>
                  t.momentum == TendanceMomentum.strongRise ||
                  t.momentum == TendanceMomentum.rising ||
                  (t.changePercent ?? 0) >= 20,
            )
            .toList();
        if (base.isEmpty) {
          base = List<TendanceTopic>.from(topics)
              .where(
                (t) =>
                    !TendanceSessionStore.isHidden(t.id) &&
                    !TendanceSessionStore.isNotRecommended(t.id),
              )
              .toList();
        }
      case TendancePeriod.week:
        base = [...base]..sort(
            (a, b) => (b.changePercent ?? 0).compareTo(a.changePercent ?? 0),
          );
      case TendancePeriod.month:
      case TendancePeriod.custom:
        base = [...base]..sort((a, b) => a.rank.compareTo(b.rank));
    }

    return base;
  }

  static List<TendancePublication> publicationsFor(
    String topicId, {
    TendanceDetailFilter filter = TendanceDetailFilter.popular,
  }) {
    var list = publications.where((p) => p.topicId == topicId).toList();
    switch (filter) {
      case TendanceDetailFilter.popular:
        break;
      case TendanceDetailFilter.recent:
        list = list.reversed.toList();
        break;
      case TendanceDetailFilter.videos:
        list =
            list.where((p) => p.type == TendancePublicationType.video).toList();
        break;
      case TendanceDetailFilter.photos:
        list =
            list.where((p) => p.type == TendancePublicationType.photo).toList();
        break;
      case TendanceDetailFilter.fuwrite:
        list = list
            .where((p) => p.type == TendancePublicationType.fuwrite)
            .toList();
        break;
      case TendanceDetailFilter.lives:
        list =
            list.where((p) => p.type == TendancePublicationType.live).toList();
        break;
      case TendanceDetailFilter.accounts:
        list = list
            .where((p) => p.type == TendancePublicationType.account)
            .toList();
        break;
    }
    return list;
  }

  static List<TendancePublication> immersiveFor(String topicId) {
    final list = immersiveVideos.where((p) => p.topicId == topicId).toList();
    if (list.isNotEmpty) return list;
    return publications
        .where(
          (p) =>
              p.topicId == topicId && p.type == TendancePublicationType.video,
        )
        .toList();
  }

  /// Nouvelles tendances mock pour le bandeau refresh.
  static const pendingNewCount = 3;
}
