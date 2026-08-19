import 'package:funet/core/models/live_stream.dart';

abstract final class LiveMockData {
  /// Handle du créateur connecté (mock) — propriétaire du live hôte.
  static const currentUserHandle = '@NovaPulse';

  static bool isHost(LiveStream stream) =>
      stream.authorHandle == currentUserHandle;

  /// Newest lives first; older ongoing streams lower in the feed.
  static final List<LiveStream> liveStreams = [
    LiveStream(
      id: 'live-01',
      title: 'Fusion keynote — en direct',
      authorHandle: '@NovaPulse',
      authorAvatar: 'https://picsum.photos/seed/live-nova/200',
      topic: 'Fusion',
      mediaUrl: 'https://picsum.photos/seed/flow-live-1/1080/720',
      viewerCount: 12400,
      startedAt: DateTime.now().subtract(const Duration(minutes: 3)),
      likeLabel: '12.4K',
      durationMinutes: 3,
    ),
    LiveStream(
      id: 'live-02',
      title: 'Neon beats · studio session',
      authorHandle: '@AikoVibe',
      authorAvatar: 'https://picsum.photos/seed/live-aiko/200',
      topic: 'Music',
      mediaUrl: 'https://picsum.photos/seed/flow-live-aiko/1080/720',
      viewerCount: 8900,
      startedAt: DateTime.now().subtract(const Duration(minutes: 8)),
      likeLabel: '8.9K',
      durationMinutes: 8,
    ),
    LiveStream(
      id: 'live-03',
      title: 'Street style drop · live Q&A',
      authorHandle: '@MilaCraft',
      authorAvatar: 'https://picsum.photos/seed/live-mila/200',
      topic: 'Fashion',
      mediaUrl: 'https://picsum.photos/seed/flow-live-mila/1080/720',
      viewerCount: 5600,
      startedAt: DateTime.now().subtract(const Duration(minutes: 12)),
      likeLabel: '5.6K',
      durationMinutes: 12,
    ),
    LiveStream(
      id: 'live-04',
      title: 'Cyber minimal walkthrough LIVE',
      authorHandle: '@LucaMotion',
      authorAvatar: 'https://picsum.photos/seed/live-luca/200',
      topic: 'Design',
      mediaUrl: 'https://picsum.photos/seed/flow-live-luca/1080/720',
      viewerCount: 4200,
      startedAt: DateTime.now().subtract(const Duration(minutes: 18)),
      likeLabel: '4.2K',
      durationMinutes: 18,
    ),
    LiveStream(
      id: 'live-05',
      title: 'Studio session · beats & chat',
      authorHandle: '@SkyRift',
      authorAvatar: 'https://picsum.photos/seed/live-sky/200',
      topic: 'Music',
      mediaUrl: 'https://picsum.photos/seed/flow-live-2/1080/720',
      viewerCount: 3100,
      startedAt: DateTime.now().subtract(const Duration(minutes: 22)),
      likeLabel: '3.1K',
      durationMinutes: 22,
    ),
    LiveStream(
      id: 'live-06',
      title: 'FuText poetry · live writing',
      authorHandle: '@KaiZen',
      authorAvatar: 'https://picsum.photos/seed/live-kai/200',
      topic: 'FuText',
      mediaUrl: 'https://picsum.photos/seed/flow-live-kai/1080/720',
      viewerCount: 2800,
      startedAt: DateTime.now().subtract(const Duration(minutes: 28)),
      likeLabel: '2.8K',
      durationMinutes: 28,
    ),
    LiveStream(
      id: 'live-07',
      title: 'Q&A créateurs · communauté FUNET',
      authorHandle: '@OceanRae',
      authorAvatar: 'https://picsum.photos/seed/live-ocean/200',
      topic: 'Community',
      mediaUrl: 'https://picsum.photos/seed/flow-live-3/1080/720',
      viewerCount: 2100,
      startedAt: DateTime.now().subtract(const Duration(minutes: 35)),
      likeLabel: '2.1K',
      durationMinutes: 35,
    ),
    LiveStream(
      id: 'live-08',
      title: 'Discovert countdown · event prep',
      authorHandle: '@LunaArc',
      authorAvatar: 'https://picsum.photos/seed/live-luna/200',
      topic: 'Discovert',
      mediaUrl: 'https://picsum.photos/seed/flow-live-luna/1080/720',
      viewerCount: 1900,
      startedAt: DateTime.now().subtract(const Duration(minutes: 42)),
      likeLabel: '1.9K',
      durationMinutes: 42,
    ),
    LiveStream(
      id: 'live-09',
      title: 'Global ranking watch party',
      authorHandle: '@Billy K.',
      authorAvatar: 'https://picsum.photos/seed/live-billy/200',
      topic: 'Ranking',
      mediaUrl: 'https://picsum.photos/seed/flow-live-billy/1080/720',
      viewerCount: 1500,
      startedAt: DateTime.now().subtract(const Duration(minutes: 55)),
      likeLabel: '1.5K',
      durationMinutes: 55,
    ),
    LiveStream(
      id: 'live-10',
      title: 'Pixel art speed paint LIVE',
      authorHandle: '@PixelNova',
      authorAvatar: 'https://picsum.photos/seed/live-pixel/200',
      topic: 'Art',
      mediaUrl: 'https://picsum.photos/seed/flow-live-pixel/1080/720',
      viewerCount: 980,
      startedAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 10)),
      likeLabel: '980',
      durationMinutes: 70,
    ),
  ];

  static List<LiveStream> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return liveStreams;

    return liveStreams.where((live) {
      return live.title.toLowerCase().contains(q) ||
          live.authorHandle.toLowerCase().contains(q) ||
          live.topic.toLowerCase().contains(q);
    }).toList();
  }

  static List<LiveComment> commentsFor(String liveId) {
    return _threadFor(liveId);
  }

  static List<LiveComment> _threadFor(String liveId) {
    return [
      LiveComment(
        id: '$liveId-c1',
        author: 'Fan_204',
        text: 'Incroyable 🔥',
        isMine: false,
        sentAt: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      LiveComment(
        id: '$liveId-c2',
        author: 'NeoViewer',
        text: 'Le son est parfait',
        isMine: false,
        sentAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      LiveComment(
        id: '$liveId-c3',
        author: 'Vous',
        text: 'Salut tout le monde 👋',
        isMine: true,
        sentAt: DateTime.now().subtract(const Duration(seconds: 45)),
      ),
      LiveComment(
        id: '$liveId-c4',
        author: 'PulseWave',
        text: 'Partagez le live !',
        isMine: false,
        sentAt: DateTime.now().subtract(const Duration(seconds: 20)),
      ),
    ];
  }

  /// Centres d’intérêt mock utilisateur — **indépendants** de Découvrir.
  ///
  /// Utilisés uniquement pour ordonner les Lives recommandés Home.
  static const preferredTopics = [
    'Music',
    'Fusion',
    'Design',
    'Fashion',
  ];

  static const preferredCreators = [
    '@AikoVibe',
    '@MilaCraft',
    '@LucaMotion',
    '@SkyRift',
  ];

  /// Lives pour Home — score préférences (pas d’historique Découvrir).
  static List<LiveStream> recommendedForHome({int limit = 6}) {
    final scored = [...liveStreams];
    scored.sort((a, b) {
      final sa = _affinityScore(a);
      final sb = _affinityScore(b);
      if (sb != sa) return sb.compareTo(sa);
      return b.viewerCount.compareTo(a.viewerCount);
    });
    return scored.take(limit).toList();
  }

  /// Raison courte pour la carte Home — uniquement si le signal est clair.
  static String? homeRecommendReason(LiveStream stream) {
    for (final c in preferredCreators) {
      if (stream.authorHandle.toLowerCase() == c.toLowerCase()) {
        return 'Créateur que vous suivez souvent';
      }
    }
    final topic = stream.topic.trim().toLowerCase();
    for (final t in preferredTopics) {
      if (topic == t.toLowerCase()) {
        return 'Proche de vos centres d’intérêt';
      }
    }
    if (stream.viewerCount >= 8000) {
      return 'Live populaire actuellement';
    }
    return null;
  }

  static int _affinityScore(LiveStream stream) {
    var score = 0;
    final topic = stream.topic.trim().toLowerCase();
    for (final t in preferredTopics) {
      if (topic == t.toLowerCase()) score += 40;
    }
    for (final c in preferredCreators) {
      if (stream.authorHandle.toLowerCase() == c.toLowerCase()) score += 55;
    }
    // Signal d’engagement mock (likes label / viewers) — pas de vue Découvrir.
    score += (stream.viewerCount / 500).round().clamp(0, 30);
    return score;
  }
}
