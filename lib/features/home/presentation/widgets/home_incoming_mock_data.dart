import 'package:funet/core/models/post_models.dart';

/// Pool mock de publications « entrantes » pour démontrer le Module 5.
///
/// Ne modifie pas [MockData.publications] — catalogue parallèle dédupliqué par id.
abstract final class HomeIncomingMockData {
  static const pool = <Publication>[
    Publication(
      id: 'home-new-1',
      authorName: 'Kai Zen',
      authorAvatar: 'https://picsum.photos/seed/home-new-1a/200',
      type: PublicationType.fuText,
      caption:
          'Une idée claire vaut mieux qu’un feed bruyant.\nNouvelle note — maintenant.',
      mediaUrl: '',
      likes: 420,
      comments: 28,
      shares: 9,
      views: 3100,
      fuTextAesthetic: FuTextAesthetic.elegantWave,
    ),
    Publication(
      id: 'home-new-2',
      authorName: 'Luna Arc',
      authorAvatar: 'https://picsum.photos/seed/home-new-2a/200',
      type: PublicationType.photo,
      caption: 'Golden hour · nouvelle série',
      mediaUrl: 'https://picsum.photos/seed/home-new-2m/800/1100',
      likes: 1800,
      comments: 64,
      shares: 22,
      views: 24000,
    ),
    Publication(
      id: 'home-new-3',
      authorName: 'Ocean Rae',
      authorAvatar: 'https://picsum.photos/seed/home-new-3a/200',
      type: PublicationType.discovert,
      caption: 'Session créateurs · ce soir',
      mediaUrl: 'https://picsum.photos/seed/home-new-3m/900/1200',
      likes: 960,
      comments: 41,
      shares: 15,
      views: 12000,
      discovertTitle: 'Discovert · Créateurs',
      eventTime: null,
    ),
    Publication(
      id: 'home-new-4',
      authorName: 'Sky Rift',
      authorAvatar: 'https://picsum.photos/seed/home-new-4a/200',
      type: PublicationType.longVideo,
      caption: 'Studio drop · extrait',
      mediaUrl: 'https://picsum.photos/seed/home-new-4m/900/1500',
      likes: 5200,
      comments: 210,
      shares: 88,
      views: 88000,
    ),
    Publication(
      id: 'home-new-5',
      authorName: 'Mila Craft',
      authorAvatar: 'https://picsum.photos/seed/home-new-5a/200',
      type: PublicationType.photo,
      caption: 'Texture & lumière — nouveau look',
      mediaUrl: 'https://picsum.photos/seed/home-new-5m/800/1100',
      likes: 2400,
      comments: 90,
      shares: 31,
      views: 41000,
    ),
  ];
}
