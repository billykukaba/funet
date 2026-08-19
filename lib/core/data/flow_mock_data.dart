enum FlowClipType { live, shortVideo }

class FlowClip {
  const FlowClip({
    required this.id,
    required this.type,
    required this.mediaUrl,
    required this.author,
    required this.caption,
    required this.likeLabel,
    required this.commentLabel,
    this.viewsLabel,
    this.liveDurationMinutes,
    this.maxLiveMinutes = 45,
    this.isShortLive = false,
    this.sourceLiveTitle,
    this.photoVideoProjectId,
    this.durationSeconds,
  });

  final String id;
  final FlowClipType type;
  final String mediaUrl;
  final String author;
  final String caption;
  final String likeLabel;
  final String commentLabel;
  final String? viewsLabel;
  final int? liveDurationMinutes;
  final int maxLiveMinutes;
  final bool isShortLive;
  final String? sourceLiveTitle;

  /// Composition photo→vidéo (éditeur FUNET).
  final String? photoVideoProjectId;
  final int? durationSeconds;

  bool get isLive => type == FlowClipType.live;
  bool get isPhotoVideo =>
      photoVideoProjectId != null && photoVideoProjectId!.isNotEmpty;
}

abstract final class FlowMockData {
  static const maxLiveDurationMinutes = 45;

  static final List<FlowClip> _dynamicShortLives = [];

  /// Main Flow feed — short videos + Short Lives (même expérience).
  static const shortVideos = [
    FlowClip(
      id: 'flow-short-1',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-1/1080/1920',
      author: '@AikoVibe',
      caption: 'Future cities at night — AI remix #flow #funet',
      likeLabel: '56K',
      commentLabel: '1.8K',
      viewsLabel: '892K',
      durationSeconds: 28,
    ),
    FlowClip(
      id: 'flow-shortlive-1',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-1/1080/1920',
      author: '@NovaPulse',
      caption: 'Extrait · Fusion keynote',
      likeLabel: '12K',
      commentLabel: '640',
      viewsLabel: '210K',
      isShortLive: true,
      sourceLiveTitle: 'Fusion keynote',
      liveDurationMinutes: 3,
      durationSeconds: 32,
    ),
    FlowClip(
      id: 'flow-short-2',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-2/1080/1920',
      author: '@LucaMotion',
      caption: 'Cyber minimal walkthrough',
      likeLabel: '31K',
      commentLabel: '640',
      viewsLabel: '1.2M',
      durationSeconds: 24,
    ),
    FlowClip(
      id: 'flow-shortlive-2',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-2/1080/1920',
      author: '@SkyRift',
      caption: 'Moment fort · Studio session',
      likeLabel: '4.8K',
      commentLabel: '190',
      viewsLabel: '88K',
      isShortLive: true,
      sourceLiveTitle: 'Studio session',
      liveDurationMinutes: 2,
      durationSeconds: 41,
    ),
    FlowClip(
      id: 'flow-short-3',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-3/1080/1920',
      author: '@MilaCraft',
      caption: 'Neon pulse edit · #funet',
      likeLabel: '18K',
      commentLabel: '420',
      viewsLabel: '540K',
      durationSeconds: 22,
    ),
    FlowClip(
      id: 'flow-shortlive-3',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-3/1080/1920',
      author: '@MilaCraft',
      caption: 'Q&A drop · Street style',
      likeLabel: '7.2K',
      commentLabel: '310',
      viewsLabel: '156K',
      isShortLive: true,
      sourceLiveTitle: 'Street style drop',
      liveDurationMinutes: 2,
      durationSeconds: 27,
    ),
    FlowClip(
      id: 'flow-shortlive-4',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-4/1080/1920',
      author: '@LucaMotion',
      caption: 'Design reveal · Cyber minimal',
      likeLabel: '9.1K',
      commentLabel: '280',
      viewsLabel: '194K',
      isShortLive: true,
      sourceLiveTitle: 'Cyber minimal walkthrough LIVE',
      liveDurationMinutes: 1,
      durationSeconds: 36,
    ),
    FlowClip(
      id: 'flow-shortlive-5',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-5/1080/1920',
      author: '@AikoVibe',
      caption: 'Beat drop · Neon night',
      likeLabel: '15K',
      commentLabel: '520',
      viewsLabel: '301K',
      isShortLive: true,
      sourceLiveTitle: 'Neon beats · studio session',
      liveDurationMinutes: 2,
      durationSeconds: 29,
    ),
    FlowClip(
      id: 'flow-shortlive-6',
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-shortlive-6/1080/1920',
      author: '@OceanRae',
      caption: 'Communauté · highlight',
      likeLabel: '3.4K',
      commentLabel: '140',
      viewsLabel: '72K',
      isShortLive: true,
      sourceLiveTitle: 'Q&A créateurs',
      liveDurationMinutes: 1,
      durationSeconds: 24,
    ),
  ];

  /// Short Lives uniquement (rails Home + Flow).
  static List<FlowClip> get shortLives {
    final base = shortVideos.where((c) => c.isShortLive);
    if (_dynamicShortLives.isEmpty) {
      return base.toList(growable: false);
    }
    return [...base, ..._dynamicShortLives];
  }

  /// Vidéos Flow recommandées Home (hors Short Live).
  static List<FlowClip> get recommendedFlowVideos => shortVideos
      .where((c) => !c.isShortLive)
      .toList(growable: false);

  /// Home Short Lives — pertinence légère + diversité créateurs, sans doublon d’id.
  static List<FlowClip> recommendedShortLivesForHome({int limit = 8}) {
    final preferred = {
      for (final c in const [
        '@AikoVibe',
        '@MilaCraft',
        '@LucaMotion',
        '@SkyRift',
        '@NovaPulse',
      ])
        c.toLowerCase(),
    };

    final pool = [...shortLives];
    pool.sort((a, b) {
      final sa = preferred.contains(a.author.toLowerCase()) ? 1 : 0;
      final sb = preferred.contains(b.author.toLowerCase()) ? 1 : 0;
      if (sb != sa) return sb.compareTo(sa);
      return (b.viewsLabel ?? '').compareTo(a.viewsLabel ?? '');
    });

    final out = <FlowClip>[];
    final seenIds = <String>{};
    final seenAuthors = <String>{};

    // 1re passe : un clip par créateur.
    for (final clip in pool) {
      if (out.length >= limit) break;
      if (!seenIds.add(clip.id)) continue;
      final author = clip.author.toLowerCase();
      if (seenAuthors.contains(author)) continue;
      seenAuthors.add(author);
      out.add(clip);
    }

    // 2e passe : compléter avec diversité (réintroduire un auteur seulement après).
    for (final clip in pool) {
      if (out.length >= limit) break;
      if (!seenIds.add(clip.id)) continue;
      out.add(clip);
    }

    return out;
  }

  static FlowClip? byId(String id) {
    for (final c in shortVideos) {
      if (c.id == id) return c;
    }
    for (final c in _dynamicShortLives) {
      if (c.id == id) return c;
    }
    for (final c in liveStreams) {
      if (c.id == id) return c;
    }
    return null;
  }

  static int indexOfShort(String id) {
    final i = shortVideos.indexWhere((c) => c.id == id);
    return i < 0 ? 0 : i;
  }

  /// LIVE sub-feature — live streams only.
  static const liveStreams = [
    FlowClip(
      id: 'flow-live-1',
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-1/1080/1920',
      author: '@NovaPulse',
      caption: 'Fusion keynote — en direct',
      likeLabel: '12.4K',
      commentLabel: '890',
      liveDurationMinutes: 32,
    ),
    FlowClip(
      id: 'flow-live-2',
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-2/1080/1920',
      author: '@SkyRift',
      caption: 'Studio session live · 15 min',
      likeLabel: '4.2K',
      commentLabel: '210',
      liveDurationMinutes: 15,
    ),
    FlowClip(
      id: 'flow-live-3',
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-3/1080/1920',
      author: '@OceanRae',
      caption: 'Q&A créateurs · 40 min',
      likeLabel: '8.1K',
      commentLabel: '1.2K',
      liveDurationMinutes: 40,
    ),
  ];

  /// HITL Jarvis — ajoute des Short Lives sans écraser le catalogue existant.
  static void addShortLivesFromEndedLive({
    required String sourceLiveId,
    required String sourceTitle,
    required String mediaUrl,
    required String author,
  }) {
    final existing = shortLives.any(
      (c) => c.id.startsWith('dyn-shortlive-$sourceLiveId'),
    );
    if (existing) return;

    for (var i = 1; i <= 2; i++) {
      _dynamicShortLives.add(
        FlowClip(
          id: 'dyn-shortlive-$sourceLiveId-$i',
          type: FlowClipType.shortVideo,
          mediaUrl: mediaUrl.isEmpty
              ? 'https://picsum.photos/seed/dyn-$sourceLiveId-$i/1080/1920'
              : mediaUrl,
          author: author,
          caption: 'Moment $i · $sourceTitle',
          likeLabel: '1.2K',
          commentLabel: '48',
          viewsLabel: '12K',
          isShortLive: true,
          sourceLiveTitle: sourceTitle,
          durationSeconds: 20 + (i * 7),
        ),
      );
    }
  }

  /// Tests uniquement — réinitialise les Short Lives dynamiques.
  static void resetDynamicShortLivesForTest() => _dynamicShortLives.clear();

  /// Publie un clip Photo→Vidéo dans le catalogue Flow (mock).
  static String addPhotoVideoClip({
    required String projectId,
    required String author,
    required String caption,
    String mediaUrl = '',
    String? coverUrl,
    int durationSeconds = 24,
  }) {
    final resolved = (coverUrl != null && coverUrl.isNotEmpty)
        ? coverUrl
        : mediaUrl;
    final id = 'pv-clip-$projectId';
    _dynamicShortLives.removeWhere((c) => c.id == id);
    _dynamicShortLives.insert(
      0,
      FlowClip(
        id: id,
        type: FlowClipType.shortVideo,
        mediaUrl: resolved.isEmpty
            ? 'https://picsum.photos/seed/$id/1080/1920'
            : resolved,
        author: author,
        caption: caption,
        likeLabel: '0',
        commentLabel: '0',
        viewsLabel: '0',
        photoVideoProjectId: projectId,
        durationSeconds: durationSeconds,
      ),
    );
    return id;
  }
}
