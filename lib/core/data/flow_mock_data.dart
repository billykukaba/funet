import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_long_video_geometry.dart';

enum FlowClipType { live, shortVideo, shortLive, longVideo }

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
    this.sourceLiveId,
    this.duration,
    this.soundId,
    this.clipId,
    this.demonstration = false,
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

  /// Live source lorsque [type] == [FlowClipType.shortLive].
  final String? sourceLiveId;

  /// Durée du média (vidéos courtes / longues). Lives utilisent [liveDurationMinutes].
  final Duration? duration;

  /// Son partagé. Null : son original de ce clip, s’il n’est pas un live.
  final String? soundId;

  /// Identité stable du clip. L’URL de lecture peut changer sans casser le son.
  final String? clipId;

  /// Vrai pour les clips de démonstration du catalogue mock.
  final bool demonstration;

  bool get isLive => type == FlowClipType.live;
  bool get isShortLive => type == FlowClipType.shortLive;

  /// Aligné sur Home : ≥ 30 min et ≤ 10 h ([FunetHomeLongVideoGeometry]).
  bool get isLongVideo {
    if (type == FlowClipType.longVideo) return true;
    if (type == FlowClipType.live || type == FlowClipType.shortLive) {
      return false;
    }
    final d = duration;
    if (d == null) return false;
    return FunetHomeLongVideoGeometry.isLongHomeVideo(d);
  }
}

abstract final class FlowMockData {
  static const maxLiveDurationMinutes = 45;

  /// Main Flow feed — short videos + Short Lives (extraits de Live).
  static const shortVideos = [
    FlowClip(
      type: FlowClipType.shortLive,
      clipId: 'flow-live-extract-1',
      mediaUrl: 'https://picsum.photos/seed/flow-live-1/1080/1920',
      author: '@NovaPulse',
      caption: 'Fusion keynote — extrait Short Live',
      likeLabel: '12.4K',
      commentLabel: '890',
      viewsLabel: '210K',
      sourceLiveId: 'live-01',
      demonstration: true,
    ),
    FlowClip(
      type: FlowClipType.shortVideo,
      clipId: 'flow-short-1',
      mediaUrl: 'https://picsum.photos/seed/flow-short-1/1080/1920',
      author: '@AikoVibe',
      caption: 'Future cities at night — AI remix #flow #funet',
      likeLabel: '56K',
      commentLabel: '1.8K',
      viewsLabel: '892K',
      demonstration: true,
    ),
    FlowClip(
      type: FlowClipType.shortVideo,
      clipId: 'flow-short-2',
      mediaUrl: 'https://picsum.photos/seed/flow-short-2/1080/1920',
      author: '@LucaMotion',
      caption: 'Cyber minimal walkthrough',
      likeLabel: '31K',
      commentLabel: '640',
      viewsLabel: '1.2M',
      demonstration: true,
    ),
    FlowClip(
      type: FlowClipType.shortVideo,
      clipId: 'flow-short-3',
      mediaUrl: 'https://picsum.photos/seed/flow-short-3/1080/1920',
      author: '@MilaCraft',
      caption: 'Neon pulse edit · #funet',
      likeLabel: '18K',
      commentLabel: '420',
      viewsLabel: '540K',
      duration: Duration(seconds: 42),
      demonstration: true,
    ),
    FlowClip(
      type: FlowClipType.longVideo,
      clipId: 'flow-long-1',
      mediaUrl: 'https://picsum.photos/seed/flow-long-1/1080/1920',
      author: '@StudioDepth',
      caption: 'Masterclass FUNET — montage immersif (45 min)',
      likeLabel: '9.2K',
      commentLabel: '510',
      viewsLabel: '180K',
      duration: Duration(minutes: 45),
      demonstration: true,
    ),
  ];

  /// Short Lives Home — max 6, dérivés de [LiveMockData].
  static List<FlowClip> shortLivesForHome({int max = 6}) {
    final lives = LiveMockData.liveStreams;
    final n = lives.length < max ? lives.length : max;
    return [
      for (var i = 0; i < n; i++)
        FlowClip(
          type: FlowClipType.shortLive,
          mediaUrl: lives[i].mediaUrl,
          author: lives[i].authorHandle,
          caption: lives[i].title,
          likeLabel: lives[i].likeLabel,
          commentLabel: '${(lives[i].viewerCount / 100).round()}',
          viewsLabel: '${lives[i].viewerCount}',
          sourceLiveId: lives[i].id,
          liveDurationMinutes: lives[i].durationMinutes,
        ),
    ];
  }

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
