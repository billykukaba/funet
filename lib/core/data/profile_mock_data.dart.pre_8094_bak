import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/profile_content_item.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/user/funet_username.dart';

/// Resolves creators for unified profile viewing across FUNET.
abstract final class ProfileMockData {
  static final Map<String, UserProfile> _lookup = () {
    final map = <String, UserProfile>{};
    void register(UserProfile user) {
      map[user.username] = user;
      map[user.displayName] = user;
      map[FunetUsername.normalizeUsername(user.displayName)] = user;
      map[user.handle] = user;
    }

    for (final user in [..._builtInUsers, ...MockData.chatUsers]) {
      register(user);
    }
    register(MockData.currentUser);
    return map;
  }();

  static final _builtInUsers = [
    UserProfile(
      id: 'u_billy',
      displayName: 'Billy K.',
      username: 'billyk',
      bio: 'Global creator · ranked #1',
      profilePicture: 'https://picsum.photos/seed/rank-1/200',
      coverImage: 'https://picsum.photos/seed/rank-cover-1/1080/540',
      followersCount: 890000,
      likesCount: 2400000,
      country: 'USA',
      city: 'Los Angeles',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['#1 Global', 'Viral King'],
      subscriptionType: SubscriptionType.premium,
      createdAt: DateTime.utc(2024, 1, 5),
    ),
    UserProfile(
      id: 'u_aiko',
      displayName: 'Aiko Vibe',
      username: 'aikovibe',
      bio: 'Tokyo rooftop sets & neon FuText.',
      profilePicture: 'https://picsum.photos/seed/rank-2/200',
      coverImage: 'https://picsum.photos/seed/rank-cover-2/1080/540',
      followersCount: 620000,
      likesCount: 2300000,
      country: 'Japan',
      city: 'Tokyo',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Trending FuText'],
      subscriptionType: SubscriptionType.premium,
      createdAt: DateTime.utc(2023, 9, 12),
    ),
    UserProfile(
      id: 'u_luca',
      displayName: 'Luca Motion',
      username: 'lucamotion',
      bio: 'Cinematic motion & Discovert host.',
      profilePicture: 'https://picsum.photos/seed/rank-3/200',
      coverImage: 'https://picsum.photos/seed/rank-cover-3/1080/540',
      followersCount: 410000,
      likesCount: 2010000,
      country: 'Italy',
      city: 'Milan',
      online: false,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Discovert Pro'],
      subscriptionType: SubscriptionType.premium,
      createdAt: DateTime.utc(2023, 5, 20),
    ),
    UserProfile(
      id: 'u_mila',
      displayName: 'Mila Craft',
      username: 'milacraft',
      bio: 'Street fashion & golden hour frames.',
      profilePicture: 'https://picsum.photos/seed/avatar-1/200',
      coverImage: 'https://picsum.photos/seed/mila-cover/1080/540',
      followersCount: 280000,
      likesCount: 890000,
      country: 'Brazil',
      city: 'São Paulo',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Style Icon'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2024, 3, 8),
    ),
    UserProfile(
      id: 'u_pixel',
      displayName: 'PixelNova',
      username: 'pixelnova',
      bio: 'Digital art drops daily.',
      profilePicture: 'https://picsum.photos/seed/discover-1/200',
      coverImage: 'https://picsum.photos/seed/pixel-cover/1080/540',
      followersCount: 42000,
      likesCount: 156000,
      country: 'UK',
      city: 'London',
      online: false,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Rising Creator'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2025, 1, 14),
    ),
    UserProfile(
      id: 'u_echo',
      displayName: 'EchoWave',
      username: 'echowave',
      bio: 'Soundscapes & live experiments.',
      profilePicture: 'https://picsum.photos/seed/discover-2/200',
      coverImage: 'https://picsum.photos/seed/echo-cover/1080/540',
      followersCount: 31000,
      likesCount: 98000,
      country: 'Germany',
      city: 'Berlin',
      online: true,
      messagingPrivacy: MessagingPrivacy.secure,
      achievements: ['Audio Lab'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2024, 11, 2),
    ),
    UserProfile(
      id: 'u_luna',
      displayName: 'LunaArc',
      username: 'lunaarc',
      bio: 'Fusion rooms & community energy.',
      profilePicture: 'https://picsum.photos/seed/suggest-3/200',
      coverImage: 'https://picsum.photos/seed/luna-cover/1080/540',
      followersCount: 54000,
      likesCount: 210000,
      country: 'France',
      city: 'Paris',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Fusion Host'],
      subscriptionType: SubscriptionType.premium,
      createdAt: DateTime.utc(2024, 6, 18),
    ),
    UserProfile(
      id: 'u_kai',
      displayName: 'KaiZen',
      username: 'kaizen',
      bio: 'Minimal FuText · max impact.',
      profilePicture: 'https://picsum.photos/seed/suggest-4/200',
      coverImage: 'https://picsum.photos/seed/kai-cover/1080/540',
      followersCount: 67000,
      likesCount: 245000,
      country: 'Japan',
      city: 'Osaka',
      online: false,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Zen Writer'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2024, 8, 30),
    ),
  ];

  static UserProfile? userForUsername(String username) {
    final q = username.trim();
    if (q.isEmpty) return null;
    return _lookup[q] ??
        _lookup[FunetUsername.normalizeUsername(q)] ??
        _lookup[FunetUsername.formatHandle(q)];
  }

  static UserProfile userForRanking(RankingEntry entry) {
    return userForUsername(entry.name) ??
        UserProfile(
          id: 'rank_${entry.rank}',
          displayName: entry.name,
          username: FunetUsername.generateUsername(entry.name),
          bio: 'Créateur FUNET · ${entry.country}',
          profilePicture: entry.avatarUrl,
          coverImage:
              'https://picsum.photos/seed/rank-cover-${entry.rank}/1080/540',
          followersCount: entry.likes ~/ 4,
          likesCount: entry.likes,
          country: entry.country,
          city: entry.country,
          online: entry.rank <= 2,
          messagingPrivacy: MessagingPrivacy.public,
          achievements: ['Top ${entry.rank}'],
          subscriptionType: SubscriptionType.free,
          createdAt: DateTime.utc(2024, 1, 1),
        );
  }

  static UserProfile userForPublication(Publication publication) {
    return userForUsername(publication.authorName) ??
        UserProfile(
          id: 'pub_${publication.id}',
          displayName: publication.authorName,
          username: FunetUsername.generateUsername(publication.authorName),
          bio: 'Créateur FUNET',
          profilePicture: publication.authorAvatar,
          coverImage:
              'https://picsum.photos/seed/pub-cover-${publication.id}/1080/540',
          followersCount: publication.likes ~/ 3,
          likesCount: publication.likes,
          country: '—',
          city: '—',
          online: false,
          messagingPrivacy: MessagingPrivacy.public,
          achievements: const [],
          subscriptionType: SubscriptionType.free,
          createdAt: DateTime.utc(2024, 1, 1),
        );
  }

  static List<ProfileContentItem> publicationsFor(UserProfile user) {
    final fromFeed = MockData.publications
        .where(
          (p) =>
              p.authorName == user.displayName ||
              p.authorName == user.username ||
              FunetUsername.normalizeUsername(p.authorName) == user.username,
        )
        .map(ProfileContentItem.fromPublication)
        .toList();

    if (fromFeed.isNotEmpty) return fromFeed;

    return _syntheticGrid(user, count: 6, prefix: 'pub');
  }

  static List<ProfileContentItem> visibilitesFor(UserProfile user) {
    final pubs = publicationsFor(user);
    final sorted = [...pubs]..sort((a, b) => b.views.compareTo(a.views));
    if (sorted.length >= 3) return sorted;

    return _syntheticGrid(user, count: 6, prefix: 'vis', sortByViews: true);
  }

  static List<ProfileContentItem> _syntheticGrid(
    UserProfile user, {
    required int count,
    required String prefix,
    bool sortByViews = false,
  }) {
    const typeLabels = ['Photo', 'Vidéo', 'FuText', 'Discovert'];
    const typeEnums = [
      PublicationType.photo,
      PublicationType.longVideo,
      PublicationType.fuText,
      PublicationType.discovert,
    ];

    final items = List.generate(count, (i) {
      final typeIndex = i % typeLabels.length;
      final views = 12000 + (i * 17300) + user.likesCount ~/ (i + 7);
      final likes = views ~/ 4;
      return ProfileContentItem(
        id: '$prefix-${user.id}-$i',
        title: '${user.displayName} · ${typeLabels[typeIndex]} ${i + 1}',
        imageUrl: 'https://picsum.photos/seed/$prefix-${user.id}-$i/600/900',
        typeLabel: typeLabels[typeIndex],
        likes: likes,
        views: views,
        type: typeEnums[typeIndex],
      );
    });

    if (sortByViews) {
      items.sort((a, b) => b.views.compareTo(a.views));
    }
    return items;
  }
}
