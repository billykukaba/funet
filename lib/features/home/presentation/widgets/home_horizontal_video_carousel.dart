import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/features/flow/presentation/widgets/flow_clip_view.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/sounds/funet_sound_catalog.dart';
import 'package:funet/features/sounds/funet_sound_chip.dart';

/// Bloc Home « Vidéos populaires » :
/// - Short Lives : rangée 3,35 × 5,00 m (2 visibles, max 6)
/// - Vidéos Flow dans Home : géométrie officielle vidéo courte Home
class HomeHorizontalVideoCarousel extends StatelessWidget {
  const HomeHorizontalVideoCarousel({
    super.key,
    this.includeShortLives = true,
    this.includeShortVideos = true,
  });

  final bool includeShortLives;
  final bool includeShortVideos;

  static List<FlowClip> get _shorts => FlowMockData.shortVideos
      .where((c) => !c.isShortLive && !c.isLongVideo)
      .toList();

  @override
  Widget build(BuildContext context) {
    final shorts = includeShortVideos ? _shorts : const <FlowClip>[];
    final shortLives =
        includeShortLives ? FlowMockData.shortLivesForHome() : const <FlowClip>[];

    if (shortLives.isEmpty && shorts.isEmpty) {
      return const SizedBox.shrink();
    }

    final title = includeShortLives && includeShortVideos
        ? 'Vidéos populaires'
        : includeShortLives
            ? 'Short Lives'
            : 'Vidéos courtes';

    final phoneWidth = MediaQuery.sizeOf(context).width;
    final feedPadding =
        HomeExploreLayout.feedHorizontalPadding(phoneWidth);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: feedPadding > 0 ? 8 : 16,
              bottom: 12,
            ),
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (shortLives.isNotEmpty && includeShortVideos) ...[
            Padding(
              padding: EdgeInsets.only(
                left: feedPadding > 0 ? 8 : 16,
                bottom: 8,
              ),
              child: const Text(
                'Short Lives',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            // Rangée Short Live — plein bord téléphone (hors padding feed).
            Builder(
              builder: (context) {
                final scale =
                    FunetHomeShortLiveGeometry.scaleFor(phoneWidth);
                final height =
                    FunetHomeShortLiveGeometry.itemHeight * scale;
                return SizedBox(
                  height: height,
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: phoneWidth,
                    maxWidth: phoneWidth,
                    child: Transform.translate(
                      offset: Offset(-feedPadding, 0),
                      child: SizedBox(
                        width: phoneWidth,
                        height: height,
                        child: FunetHomeShortLiveRow(clips: shortLives),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
          if (shortLives.isNotEmpty && shorts.isNotEmpty)
            const SizedBox(height: 16),
          for (var i = 0; i < shorts.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            _FlowHomeVideoPublication(clip: shorts[i]),
          ],
        ],
      ),
    );
  }
}

/// Vidéo Flow affichée dans Home — même cadre que les vidéos courtes Home.
class _FlowHomeVideoPublication extends StatelessWidget {
  const _FlowHomeVideoPublication({required this.clip});

  final FlowClip clip;

  void _open(BuildContext context) {
    openFunetFullscreen(
      context,
      Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: FlowShortClipView(clip: clip),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final feedPadding =
        HomeExploreLayout.feedHorizontalPadding(phoneWidth);
    final scale = FunetHomeVideoGeometry.scaleFor(phoneWidth);
    final height = FunetHomeVideoGeometry.videoHeight * scale;

    final target = FunetContentTarget.fromFlowClip(clip);
    final reactions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
      shareLabel: 'Partager',
      includeViews: false,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (clip.caption.trim().isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: feedPadding > 0 ? 8 : 16,
            ),
            child: Text(
              clip.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.3,
              ),
            ),
          ),
        if (clip.caption.trim().isNotEmpty) const SizedBox(height: 10),
        if (FunetSoundCatalog.forClip(clip) case final sound?)
          Padding(
            padding: EdgeInsets.only(
              left: feedPadding > 0 ? 8 : 16,
              bottom: 8,
            ),
            child: FunetSoundChip(sound: sound),
          ),
        SizedBox(
          height: height,
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: phoneWidth,
            maxWidth: phoneWidth,
            child: Transform.translate(
              offset: Offset(-feedPadding, 0),
              child: SizedBox(
                width: phoneWidth,
                child: FunetHomeVideoPublication(
                  reactions: reactions,
                  video: GestureDetector(
                    onTap: () => _open(context),
                    child: FunetControllableVideo(
                      videoId: 'home-flow-${clip.mediaUrl.hashCode}',
                      scrollAutoplay: true,
                      showDuration: true,
                      compact: true,
                      duration: funetSeededDuration(
                        'flow-${clip.mediaUrl.hashCode}',
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            clip.mediaUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const ColoredBox(
                                color: Color(0xFF0A1120),
                              );
                            },
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Color(0xCC000000),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Text(
                                '${clip.author} · ${clip.viewsLabel ?? '0'} vues',
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
