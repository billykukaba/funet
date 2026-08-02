import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

class MockData {
  const MockData._();

  /// Toujours synchronisé avec [FunetCurrentUserStore] (photo live).
  static UserProfile get currentUser => FunetCurrentUserStore.instance.user;

  static const ranking = [
    RankingEntry(
      name: 'Aiko Vibe',
      country: 'Japan',
      likes: 2300000,
      rank: 1,
      avatarUrl: 'https://i.pravatar.cc/150?img=1',
    ),
    RankingEntry(
      name: 'Luca Motion',
      country: 'Italy',
      likes: 2010000,
      rank: 2,
      avatarUrl: 'https://i.pravatar.cc/150?img=2',
    ),
    RankingEntry(
      name: 'NovaPulse',
      country: 'Sierra Leone',
      likes: 432800,
      rank: 3,
      avatarUrl: 'https://i.pravatar.cc/150?img=3',
    ),
    RankingEntry(
      name: 'Mila Craft',
      country: 'Brazil',
      likes: 399400,
      rank: 4,
      avatarUrl: 'https://i.pravatar.cc/150?img=4',
    ),
  ];

  static const stories = [
    'https://picsum.photos/seed/story-1/540/900',
    'https://picsum.photos/seed/story-2/540/900',
    'https://picsum.photos/seed/story-3/540/900',
    'https://picsum.photos/seed/story-4/540/900',
  ];

  static final publications = <Publication>[
    const Publication(
      id: 'p1',
      authorName: 'Mila Craft',
      authorAvatar: 'https://picsum.photos/seed/avatar-1/200',
      type: PublicationType.photo,
      caption: 'Street fashion from Lagos at golden hour.',
      mediaUrl: 'https://picsum.photos/seed/photo-1/800/1100',
      likes: 22100,
      comments: 1200,
      shares: 488,
      views: 98000,
    ),
    const Publication(
      id: 'p2',
      authorName: 'Aiko Vibe',
      authorAvatar: 'https://picsum.photos/seed/avatar-2/200',
      type: PublicationType.longVideo,
      caption: 'Behind the scenes of a Tokyo rooftop live set.',
      mediaUrl: 'https://picsum.photos/seed/video-1/900/1500',
      likes: 88900,
      comments: 4100,
      shares: 2100,
      views: 520000,
    ),
    const Publication(
      id: 'p3',
      authorName: 'NovaPulse',
      authorAvatar: 'https://picsum.photos/seed/avatar-3/200',
      type: PublicationType.fuText,
      caption:
          'Virality follows authenticity.\nLikes are earned — never bought.',
      mediaUrl: '',
      likes: 12000,
      comments: 744,
      shares: 0,
      views: 42000,
      fuTextAesthetic: FuTextAesthetic.neonGlow,
    ),
    const Publication(
      id: 'p3b',
      authorName: 'Mila Craft',
      authorAvatar: 'https://picsum.photos/seed/avatar-1/200',
      type: PublicationType.fuText,
      caption: 'The future speaks in light.',
      mediaUrl: '',
      likes: 8400,
      comments: 412,
      shares: 0,
      views: 28000,
      fuTextAesthetic: FuTextAesthetic.elegantWave,
    ),
    Publication(
      id: 'p4',
      authorName: 'Luca Motion',
      authorAvatar: 'https://picsum.photos/seed/avatar-4/200',
      type: PublicationType.discovert,
      discovertTitle: 'Fusion Global Keynote',
      caption: 'World creators welcome. Be there live.',
      mediaUrl: 'https://picsum.photos/seed/discovert-1/900/1200',
      likes: 32100,
      comments: 1830,
      shares: 901,
      views: 152000,
      eventTime: DateTime.now().add(const Duration(hours: 2)),
    ),
    const Publication(
      id: 'p5',
      authorName: 'SkyRift',
      authorAvatar: 'https://picsum.photos/seed/avatar-sky/200',
      type: PublicationType.photo,
      caption: 'Studio night — trois angles depuis Montréal.',
      mediaUrl: 'https://picsum.photos/seed/gallery-a/600/800',
      likes: 15400,
      comments: 920,
      shares: 310,
      views: 76000,
    ),
    const Publication(
      id: 'p6',
      authorName: 'OceanRae',
      authorAvatar: 'https://picsum.photos/seed/avatar-ocean/200',
      type: PublicationType.photo,
      caption: 'Coucher de soleil sur Accra — vibes FUNET.',
      mediaUrl: 'https://picsum.photos/seed/classic-photo/900/600',
      likes: 9800,
      comments: 540,
      shares: 210,
      views: 41000,
    ),
  ];

  static final chatUsers = [
    UserProfile(
      id: 'c1',
      displayName: 'SkyRift',
      username: 'skyrift',
      bio: 'Flow creator',
      profilePicture: 'https://picsum.photos/seed/chat-1/200',
      coverImage: 'https://picsum.photos/seed/chat-cover-1/900/500',
      followersCount: 1200,
      likesCount: 80200,
      country: 'Canada',
      city: 'Montreal',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: ['Viral clip'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2024, 4, 2),
    ),
    UserProfile(
      id: 'c2',
      displayName: 'OceanRae',
      username: 'oceanrae',
      bio: 'Voice rooms',
      profilePicture: 'https://picsum.photos/seed/chat-2/200',
      coverImage: 'https://picsum.photos/seed/chat-cover-2/900/500',
      followersCount: 850,
      likesCount: 61220,
      country: 'Ghana',
      city: 'Accra',
      online: false,
      messagingPrivacy: MessagingPrivacy.secure,
      achievements: ['Fusion regular'],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2023, 1, 8),
    ),
  ];
}
