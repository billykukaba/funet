import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_home_fullscreen_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live_geometry.dart';

/// Carte Short Live Home — 3,35 × 5,00 m, label discret FUNET.
class FunetHomeShortLiveCard extends StatelessWidget {
  const FunetHomeShortLiveCard({
    super.key,
    required this.clip,
    this.onTap,
    this.scale,
    this.isActive = false,
  });

  final FlowClip clip;
  final VoidCallback? onTap;

  /// Si null, dérivé de [LayoutBuilder] / MediaQuery.
  final double? scale;

  /// Preview vidéo uniquement si la carte est visible (ressources).
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final s = scale ??
            FunetHomeShortLiveGeometry.scaleFor(
              MediaQuery.sizeOf(context).width,
            );

        final width = FunetHomeShortLiveGeometry.itemWidth * s;
        final height = FunetHomeShortLiveGeometry.itemHeight * s;
        final radius = FunetHomeShortLiveGeometry.cornerRadius * s;
        final videoId =
            'home-short-live-${clip.sourceLiveId ?? clip.mediaUrl.hashCode}';

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // IgnorePointer : le tap carte ouvre le plein écran
                  // (évite conflit avec les gestes du lecteur).
                  IgnorePointer(
                    child: FunetControllableVideo(
                      videoId: videoId,
                      playbackMode: FunetVideoPlaybackMode.shortLivePreview,
                      duration: FunetHomeShortLiveGeometry.previewDuration,
                      scrollAutoplay: false,
                      showDuration: false,
                      compact: true,
                      isActive: isActive,
                      child: Image.network(
                        clip.mediaUrl,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: Color(0xFF0A1120),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0.16 * s,
                    top: 0.16 * s,
                    child: const FunetShortLiveLabel(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Label discret « SHORT LIVE ».
class FunetShortLiveLabel extends StatelessWidget {
  const FunetShortLiveLabel({super.key, this.compact = true});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(compact ? 6 : 8),
      ),
      child: Text(
        'SHORT LIVE',
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 9.5 : 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Rangée horizontale Home — 2 cartes visibles, scroll, max 6.
class FunetHomeShortLiveRow extends StatefulWidget {
  const FunetHomeShortLiveRow({
    super.key,
    this.clips,
    this.onShortLiveTap,
  });

  final List<FlowClip>? clips;
  final ValueChanged<int>? onShortLiveTap;

  static void openFullscreen(
    BuildContext context,
    FlowClip clip, {
    List<FlowClip>? playlist,
  }) {
    final items = (playlist ?? FlowMockData.shortLivesForHome())
        .where((c) => c.isShortLive)
        .take(FunetHomeShortLiveGeometry.maxItems)
        .toList();
    var index = items.indexWhere(
      (c) =>
          c.mediaUrl == clip.mediaUrl ||
          c.sourceLiveId == clip.sourceLiveId,
    );
    if (index < 0) {
      items.insert(0, clip);
      index = 0;
    }
    openFunetFullscreen(
      context,
      FunetShortLiveFullscreenPage(
        clip: clip,
        playlist: items,
        initialIndex: index,
      ),
    );
  }

  @override
  State<FunetHomeShortLiveRow> createState() => _FunetHomeShortLiveRowState();
}

class _FunetHomeShortLiveRowState extends State<FunetHomeShortLiveRow> {
  final _scrollController = ScrollController();
  var _activeIndices = const <int>{0, 1};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateActiveIndices);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updateActiveIndices();
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateActiveIndices)
      ..dispose();
    super.dispose();
  }

  void _updateActiveIndices() {
    if (!_scrollController.hasClients) return;
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final scale = FunetHomeShortLiveGeometry.scaleFor(phoneWidth);
    final cardW = FunetHomeShortLiveGeometry.itemWidth * scale;
    final gap = FunetHomeShortLiveGeometry.itemSpacing * scale;
    final inset = FunetHomeShortLiveGeometry.sideInset * scale;
    final stride = cardW + gap;
    final offset = _scrollController.offset;
    final viewport = _scrollController.position.viewportDimension;

    // Cartes dont le centre est dans le viewport (max 2 visibles).
    final next = <int>{};
    final count = FunetHomeShortLiveGeometry.maxItems;
    for (var i = 0; i < count; i++) {
      final left = inset + i * stride;
      final center = left + cardW / 2;
      final visibleLeft = offset;
      final visibleRight = offset + viewport;
      if (center >= visibleLeft && center <= visibleRight) {
        next.add(i);
      }
    }
    if (next.isEmpty) {
      final first = ((offset + inset) / stride).floor().clamp(0, count - 1);
      next.add(first);
      if (first + 1 < count) next.add(first + 1);
    }
    if (!_setEquals(next, _activeIndices)) {
      setState(() => _activeIndices = next);
    }
  }

  bool _setEquals(Set<int> a, Set<int> b) {
    if (a.length != b.length) return false;
    for (final v in a) {
      if (!b.contains(v)) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final items = (widget.clips ?? FlowMockData.shortLivesForHome())
        .where((c) => c.isShortLive)
        .take(FunetHomeShortLiveGeometry.maxItems)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();

    final phoneWidth = MediaQuery.sizeOf(context).width;
    final scale = FunetHomeShortLiveGeometry.scaleFor(phoneWidth);
    final spacing = FunetHomeShortLiveGeometry.itemSpacing * scale;
    final height = FunetHomeShortLiveGeometry.itemHeight * scale;
    final inset = FunetHomeShortLiveGeometry.sideInset * scale;

    return SizedBox(
      height: height,
      child: NotificationListener<ScrollNotification>(
        onNotification: (_) => false,
        child: ListView.separated(
          key: const Key('short-live-home-row'),
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          primary: false,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: inset),
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(width: spacing),
          itemBuilder: (context, index) {
            final clip = items[index];
            return FunetHomeShortLiveCard(
              clip: clip,
              scale: scale,
              isActive: _activeIndices.contains(index),
              onTap: () {
                widget.onShortLiveTap?.call(index);
                FunetHomeShortLiveRow.openFullscreen(
                  context,
                  clip,
                  playlist: items,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Plein écran Short Live — délègue au shell Home (swipe H + réactions).
class FunetShortLiveFullscreenPage extends StatelessWidget {
  const FunetShortLiveFullscreenPage({
    super.key,
    required this.clip,
    this.playlist,
    this.initialIndex = 0,
  });

  final FlowClip clip;
  final List<FlowClip>? playlist;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final items = (playlist ?? FlowMockData.shortLivesForHome())
        .where((c) => c.isShortLive)
        .toList();
    final list = items.isEmpty ? [clip] : items;
    final index = initialIndex.clamp(0, list.length - 1);

    // Construit via le même chemin que [FunetHomeFullscreenPage.openShortLives]
    // pour partager swipe, réactions, retour et activation vidéo.
    return _ShortLiveFullscreenHost(
      clips: list,
      initialIndex: index,
    );
  }
}

/// Host interne — expose le même type pour les tests (`FunetShortLiveFullscreenPage`).
class _ShortLiveFullscreenHost extends StatelessWidget {
  const _ShortLiveFullscreenHost({
    required this.clips,
    required this.initialIndex,
  });

  final List<FlowClip> clips;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    final pages = [
      for (var i = 0; i < clips.length; i++)
        FunetShortLiveFullscreenBody(
          clip: clips[i],
          pageIndex: i,
        ),
    ];
    FunetContentTarget targetFor(FlowClip item) => FunetContentTarget(
          id: item.sourceLiveId ?? item.mediaUrl,
          title: item.caption,
          kind: FunetContentKind.shortVideo,
          subtitle: item.author,
          mediaUrl: item.mediaUrl,
        );

    return FunetHomeFullscreenPage(
      type: FunetHomeFullscreenType.shortLive,
      content: pages[initialIndex],
      horizontalItems: pages,
      pageTargets: [for (final item in clips) targetFor(item)],
      initialIndex: initialIndex,
      target: targetFor(clips[initialIndex]),
    );
  }
}

/// Corps plein écran d’un Short Live — lecture seule si page active.
class FunetShortLiveFullscreenBody extends StatelessWidget {
  const FunetShortLiveFullscreenBody({
    super.key,
    required this.clip,
    required this.pageIndex,
  });

  final FlowClip clip;
  final int pageIndex;

  @override
  Widget build(BuildContext context) {
    final activeIndex = FunetShortLiveActivePage.of(context);
    final isActive = activeIndex == null || activeIndex == pageIndex;
    final videoId =
        'short-live-full-${clip.sourceLiveId ?? clip.mediaUrl.hashCode}';

    return Stack(
      fit: StackFit.expand,
      children: [
        FunetControllableVideo(
          videoId: videoId,
          playbackMode: FunetVideoPlaybackMode.fullscreenFullPlayback,
          duration: FunetHomeShortLiveGeometry.fullPlaybackDuration,
          scrollAutoplay: false,
          showDuration: true,
          compact: false,
          isActive: isActive,
          child: Image.network(
            clip.mediaUrl,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Colors.black),
          ),
        ),
        const Positioned(
          left: 52,
          top: 14,
          child: FunetShortLiveLabel(compact: false),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 96,
          child: Text(
            '${clip.author} · ${clip.caption}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Index de page Short Live active (plein écran) — pour pause hors écran.
class FunetShortLiveActivePage extends InheritedWidget {
  const FunetShortLiveActivePage({
    super.key,
    required this.index,
    required super.child,
  });

  final int index;

  static int? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<FunetShortLiveActivePage>()
        ?.index;
  }

  @override
  bool updateShouldNotify(FunetShortLiveActivePage oldWidget) =>
      index != oldWidget.index;
}
