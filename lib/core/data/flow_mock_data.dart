enum FlowClipType { live, shortVideo }

class FlowClip {
  const FlowClip({
    required this.type,
    required this.mediaUrl,
    required this.author,
    required this.caption,
    required this.likeLabel,
    required this.commentLabel,
    this.viewsLabel,
    this.liveDurationMinutes,
    this.maxLiveMinutes = 45,
  });

  final FlowClipType type;
  final String mediaUrl;
  final String author;
  final String caption;
  final String likeLabel;
  final String commentLabel;
  final String? viewsLabel;
  final int? liveDurationMinutes;
  final int maxLiveMinutes;

  bool get isLive => type == FlowClipType.live;
}

abstract final class FlowMockData {
  static const maxLiveDurationMinutes = 45;

  /// Main Flow feed — short videos only.
  static const shortVideos = [
    FlowClip(
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-1/1080/1920',
      author: '@AikoVibe',
      caption: 'Future cities at night — AI remix #flow #funet',
      likeLabel: '56K',
      commentLabel: '1.8K',
      viewsLabel: '892K',
    ),
    FlowClip(
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-2/1080/1920',
      author: '@LucaMotion',
      caption: 'Cyber minimal walkthrough',
      likeLabel: '31K',
      commentLabel: '640',
      viewsLabel: '1.2M',
    ),
    FlowClip(
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-3/1080/1920',
      author: '@MilaCraft',
      caption: 'Neon pulse edit · #funet',
      likeLabel: '18K',
      commentLabel: '420',
      viewsLabel: '540K',
    ),
  ];

  /// LIVE sub-feature — live streams only.
  static const liveStreams = [
    FlowClip(
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-1/1080/1920',
      author: '@NovaPulse',
      caption: 'Fusion keynote — en direct',
      likeLabel: '12.4K',
      commentLabel: '890',
      liveDurationMinutes: 32,
    ),
    FlowClip(
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-2/1080/1920',
      author: '@SkyRift',
      caption: 'Studio session live · 15 min',
      likeLabel: '4.2K',
      commentLabel: '210',
      liveDurationMinutes: 15,
    ),
    FlowClip(
      type: FlowClipType.live,
      mediaUrl: 'https://picsum.photos/seed/flow-live-3/1080/1920',
      author: '@OceanRae',
      caption: 'Q&A créateurs · 40 min',
      likeLabel: '8.1K',
      commentLabel: '1.2K',
      liveDurationMinutes: 40,
    ),
  ];
}
