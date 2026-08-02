import 'package:funet/core/models/post_models.dart';

enum RankingScope {
  global,
  continental,
  national,
  city,
  friends,
}

enum ExploreCategory {
  trendingPosts,
  trendingVideos,
  trendingCreators,
  trendingFuText,
  discovert,
  lives,
  events,
}

class ExploreGridItem {
  const ExploreGridItem({
    required this.title,
    required this.imageUrl,
    required this.typeLabel,
    required this.authorUsername,
  });

  final String title;
  final String imageUrl;
  final String typeLabel;
  final String authorUsername;
}

enum AlertCategory {
  likes,
  comments,
  follows,
  liveAnnouncements,
  discovertEvents,
  mentions,
  messages,
}

class FunetNotification {
  const FunetNotification({
    required this.title,
    required this.body,
    required this.category,
    required this.timeAgo,
    this.actorUsername,
    this.jarvisImportant = false,
    this.id,
  });

  final String title;
  final String body;
  final AlertCategory category;
  final String timeAgo;
  final String? actorUsername;
  final bool jarvisImportant;
  final String? id;

  String get stableId =>
      id ?? '$category-$title-$actorUsername-$timeAgo';
}

abstract final class HomeMockData {
  static const rankingScopes = RankingScope.values;

  static String rankingScopeLabel(RankingScope scope) {
    switch (scope) {
      case RankingScope.global:
        return 'Classement global';
      case RankingScope.continental:
        return 'Classement continental';
      case RankingScope.national:
        return 'Classement national';
      case RankingScope.city:
        return 'Classement ville';
      case RankingScope.friends:
        return 'Classement amis (abonnements)';
    }
  }

  static List<RankingEntry> rankingFor(RankingScope scope) {
    final base = [
      const RankingEntry(
        name: 'Billy K.',
        country: 'USA',
        likes: 2400000,
        rank: 1,
        avatarUrl: 'https://picsum.photos/seed/rank-1/200',
      ),
      const RankingEntry(
        name: 'Aiko Vibe',
        country: 'Japan',
        likes: 2300000,
        rank: 2,
        avatarUrl: 'https://picsum.photos/seed/rank-2/200',
      ),
      const RankingEntry(
        name: 'Luca Motion',
        country: 'Italy',
        likes: 2010000,
        rank: 3,
        avatarUrl: 'https://picsum.photos/seed/rank-3/200',
      ),
      const RankingEntry(
        name: 'NovaPulse',
        country: 'Sierra Leone',
        likes: 432800,
        rank: 4,
        avatarUrl: 'https://picsum.photos/seed/rank-4/200',
      ),
    ];
    if (scope == RankingScope.friends) {
      return base.take(3).toList();
    }
    return base;
  }

  static String exploreLabel(ExploreCategory c) {
    switch (c) {
      case ExploreCategory.trendingPosts:
        return 'Publications tendance';
      case ExploreCategory.trendingVideos:
        return 'Vidéos tendance';
      case ExploreCategory.trendingCreators:
        return 'Créateurs tendance';
      case ExploreCategory.trendingFuText:
        return 'FuText tendance';
      case ExploreCategory.discovert:
        return 'Discovert';
      case ExploreCategory.lives:
        return 'Lives tendance';
      case ExploreCategory.events:
        return 'Événements tendance';
    }
  }

  static const _exploreAuthors = [
    'Aiko Vibe',
    'Mila Craft',
    'Luca Motion',
    'Billy K.',
    'NovaPulse',
    'SkyRift',
  ];

  static List<ExploreGridItem> exploreItems(ExploreCategory category) {
    final seed = category.name;
    return List.generate(9, (i) {
      return ExploreGridItem(
        title: '${exploreLabel(category)} ${i + 1}',
        imageUrl: 'https://picsum.photos/seed/$seed-$i/600/1000',
        typeLabel: exploreLabel(category),
        authorUsername: _exploreAuthors[i % _exploreAuthors.length],
      );
    });
  }

  static String alertCategoryLabel(AlertCategory category) {
    switch (category) {
      case AlertCategory.likes:
        return 'Likes';
      case AlertCategory.comments:
        return 'Commentaires';
      case AlertCategory.follows:
        return 'Abonnements';
      case AlertCategory.mentions:
        return 'Mentions';
      case AlertCategory.liveAnnouncements:
        return 'Lives';
      case AlertCategory.discovertEvents:
        return 'Discovert';
      case AlertCategory.messages:
        return 'Messages';
    }
  }

  static const notifications = [
    FunetNotification(
      id: 'alert-fusion-invite',
      title: 'Invitation Fusion',
      body: 'Billy K. vous invite en Fusion maintenant.',
      category: AlertCategory.discovertEvents,
      timeAgo: '1 min',
      actorUsername: 'Billy K.',
      jarvisImportant: true,
    ),
    FunetNotification(
      id: 'alert-message-neville',
      title: 'Message important',
      body: 'Neville vient de t\'envoyer un message.',
      category: AlertCategory.messages,
      timeAgo: '3 min',
      actorUsername: 'Neville',
      jarvisImportant: true,
    ),
    FunetNotification(
      id: 'alert-live-started',
      title: 'Live important',
      body: 'Fusion keynote — en direct vient de commencer.',
      category: AlertCategory.liveAnnouncements,
      timeAgo: '5 min',
      jarvisImportant: true,
    ),
    FunetNotification(
      id: 'alert-security',
      title: 'Alerte sécurité',
      body: 'Nouvelle connexion détectée sur votre compte.',
      category: AlertCategory.mentions,
      timeAgo: '10 min',
      jarvisImportant: true,
    ),
    FunetNotification(
      id: 'alert-event',
      title: 'Événement FUNET',
      body: 'Fusion Global Keynote commence dans 30 minutes.',
      category: AlertCategory.discovertEvents,
      timeAgo: '15 min',
      jarvisImportant: true,
    ),
    FunetNotification(
      title: 'Nouveau like',
      body: 'Aiko Vibe a aimé votre publication.',
      category: AlertCategory.likes,
      timeAgo: '2 min',
      actorUsername: 'Aiko Vibe',
    ),
    FunetNotification(
      title: 'Commentaire',
      body: 'Luca Motion: "Incroyable 🔥"',
      category: AlertCategory.comments,
      timeAgo: '12 min',
      actorUsername: 'Luca Motion',
    ),
    FunetNotification(
      title: 'Nouvel abonné',
      body: 'Mila Craft vous suit maintenant.',
      category: AlertCategory.follows,
      timeAgo: '1 h',
      actorUsername: 'Mila Craft',
    ),
    FunetNotification(
      title: 'Live bientôt',
      body: 'SkyRift démarre un live dans 15 minutes.',
      category: AlertCategory.liveAnnouncements,
      timeAgo: '2 h',
    ),
    FunetNotification(
      title: 'Discovert',
      body: 'Fusion Global Keynote commence dans 2h.',
      category: AlertCategory.discovertEvents,
      timeAgo: '3 h',
    ),
    FunetNotification(
      title: 'Mention',
      body: 'OceanRae vous a mentionné dans un FuText.',
      category: AlertCategory.mentions,
      timeAgo: '5 h',
      actorUsername: 'OceanRae',
    ),
    FunetNotification(
      title: 'Message',
      body: 'SkyRift: "On se voit en Fusion ?"',
      category: AlertCategory.messages,
      timeAgo: '8 h',
      actorUsername: 'SkyRift',
    ),
  ];
}
