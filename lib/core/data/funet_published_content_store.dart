import 'package:flutter/foundation.dart';
import 'package:funet/core/models/home_short_clip.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_badge_kind.dart';
import 'package:funet/core/video/funet_video_urls.dart';

/// Contenu publié après confirmation auteur (replay LIVE, Short Lives…).
class FunetPublishedContentStore extends ChangeNotifier {
  FunetPublishedContentStore._() {
    _seed();
  }

  static final FunetPublishedContentStore instance =
      FunetPublishedContentStore._();

  final List<Publication> _pastLives = [];
  final List<HomeShortClip> _shortLives = [];
  final List<HomeShortClip> _flowShorts = [];
  final List<HomeShortClip> _announcements = [];

  List<Publication> get pastLives => List.unmodifiable(_pastLives);
  List<HomeShortClip> get shortLives => List.unmodifiable(_shortLives);
  List<HomeShortClip> get flowShorts => List.unmodifiable(_flowShorts);
  List<HomeShortClip> get announcements => List.unmodifiable(_announcements);

  void _seed() {
    final now = DateTime.now();
    _pastLives.add(
      Publication(
        id: 'past-live-seed-1',
        authorName: 'Aiko Vibe',
        authorAvatar: 'https://picsum.photos/seed/avatar-2/200',
        type: PublicationType.longVideo,
        caption: 'Rooftop session — replay du direct.',
        mediaUrl: FunetVideoUrls.samples[0],
        likes: 12400,
        comments: 890,
        shares: 320,
        views: 88000,
        publishedAt: now.subtract(const Duration(hours: 5)),
        badgeKind: PublicationBadgeKind.livePast,
        liveHeldAt: now.subtract(const Duration(hours: 8)),
      ),
    );
    _flowShorts.addAll([
      HomeShortClip(
        id: 'home-flow-1',
        kind: HomeShortClipKind.flow,
        mediaUrl: FunetVideoUrls.samples[0],
        author: '@AikoVibe',
        authorUsername: 'Aiko Vibe',
        caption: 'Night remix',
        likeLabel: '12K',
        commentLabel: '420',
        publishedAt: now.subtract(const Duration(hours: 2)),
      ),
      HomeShortClip(
        id: 'home-flow-2',
        kind: HomeShortClipKind.flow,
        mediaUrl: FunetVideoUrls.samples[1],
        author: '@LucaMotion',
        authorUsername: 'Luca Motion',
        caption: 'Cyber walk',
        likeLabel: '8.1K',
        commentLabel: '210',
        publishedAt: now.subtract(const Duration(hours: 6)),
      ),
      HomeShortClip(
        id: 'home-flow-3',
        kind: HomeShortClipKind.flow,
        mediaUrl: FunetVideoUrls.samples[2],
        author: '@MilaCraft',
        authorUsername: 'Mila Craft',
        caption: 'Neon pulse',
        likeLabel: '5.4K',
        commentLabel: '160',
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
    ]);
    _shortLives.addAll([
      HomeShortClip(
        id: 'home-sl-1',
        kind: HomeShortClipKind.shortLive,
        mediaUrl: FunetVideoUrls.samples[1],
        author: '@NovaPulse',
        authorUsername: 'NovaPulse',
        caption: 'Meilleur moment — drop',
        likeLabel: '3.2K',
        commentLabel: '98',
        publishedAt: now.subtract(const Duration(hours: 3)),
      ),
      HomeShortClip(
        id: 'home-sl-2',
        kind: HomeShortClipKind.shortLive,
        mediaUrl: FunetVideoUrls.samples[3],
        author: '@NovaPulse',
        authorUsername: 'NovaPulse',
        caption: 'Q&A highlight',
        likeLabel: '2.1K',
        commentLabel: '54',
        publishedAt: now.subtract(const Duration(hours: 4)),
      ),
    ]);
    _announcements.addAll([
      HomeShortClip(
        id: 'home-ann-1',
        kind: HomeShortClipKind.announcement,
        mediaUrl: FunetVideoUrls.samples[4],
        author: '@SkyRift',
        authorUsername: 'SkyRift',
        caption: 'Keynote demain 20h',
        likeLabel: '0',
        commentLabel: '44',
        publishedAt: now.subtract(const Duration(minutes: 40)),
      ),
      HomeShortClip(
        id: 'home-ann-2',
        kind: HomeShortClipKind.announcement,
        mediaUrl: FunetVideoUrls.samples[2],
        author: '@OceanRae',
        authorUsername: 'OceanRae',
        caption: 'Session creators vendredi',
        likeLabel: '0',
        commentLabel: '21',
        publishedAt: now.subtract(const Duration(hours: 12)),
      ),
    ]);
  }

  /// Publications LIVE passés à injecter dans le fil Home.
  List<Publication> homePastLivePosts() => List.of(_pastLives);

  void publishPastLive(Publication post) {
    _pastLives.insert(0, post);
    notifyListeners();
  }

  void addShortLives(List<HomeShortClip> clips) {
    _shortLives.insertAll(0, clips);
    notifyListeners();
  }
}
