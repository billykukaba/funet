import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live_geometry.dart';

/// ============================================================
/// FUNET — HOME — FULLSCREEN PUBLICATION
/// ============================================================
///
/// Réactions en bas (Like · Commentaire · Partage · Télécharger).
/// FuTexte : exception — ne pas forcer cette barre.
/// ============================================================

enum FunetHomeFullscreenType {
  photo,
  shortVideo,
  longVideo,
  shortLive,
  fusionPhotos,
  fuTexte,
}

/// Coquille plein écran Home — navigation + réactions bas.
class FunetHomeFullscreenPage extends StatefulWidget {
  const FunetHomeFullscreenPage({
    super.key,
    required this.type,
    required this.content,
    required this.target,
    this.horizontalItems,
    this.pageTargets,
    this.initialIndex = 0,
    this.preserveExistingFullscreen = false,
  });

  final FunetHomeFullscreenType type;
  final Widget content;
  final FunetContentTarget target;

  /// Short Live : pages horizontales (plein écran conservé).
  final List<Widget>? horizontalItems;
  final List<FunetContentTarget>? pageTargets;
  final int initialIndex;

  /// FuTexte : conserve son système existant (pas de barre bas).
  final bool preserveExistingFullscreen;

  /// Photo / vidéo publication Home.
  static void openPublication(
    BuildContext context, {
    required Publication post,
    required FunetHomeFullscreenType type,
    required Widget content,
  }) {
    if (type == FunetHomeFullscreenType.fuTexte) return;
    openFunetFullscreen(
      context,
      FunetHomeFullscreenPage(
        type: type,
        content: content,
        target: FunetContentTarget.fromPublication(post),
      ),
    );
  }

  /// Short Lives — swipe horizontal entre items.
  static void openShortLives(
    BuildContext context, {
    required List<FlowClip> clips,
    int initialIndex = 0,
  }) {
    final items = clips.where((c) => c.isShortLive).toList();
    if (items.isEmpty) return;
    final safe = initialIndex.clamp(0, items.length - 1);
    final pages = [
      for (final clip in items) _ShortLiveFullscreenBody(clip: clip),
    ];
    FunetContentTarget targetFor(FlowClip clip) => FunetContentTarget(
          id: clip.sourceLiveId ?? clip.mediaUrl,
          title: clip.caption,
          kind: FunetContentKind.shortVideo,
          subtitle: clip.author,
          mediaUrl: clip.mediaUrl,
        );
    openFunetFullscreen(
      context,
      FunetHomeFullscreenPage(
        type: FunetHomeFullscreenType.shortLive,
        content: pages[safe],
        horizontalItems: pages,
        pageTargets: [for (final clip in items) targetFor(clip)],
        initialIndex: safe,
        target: targetFor(items[safe]),
      ),
    );
  }

  /// Fusion Photos — galerie multi-photos, une publication.
  static void openFusionPhotos(
    BuildContext context, {
    required Publication post,
    required List<String> imageUrls,
    int initialIndex = 0,
  }) {
    if (imageUrls.isEmpty) return;
    final safe = initialIndex.clamp(0, imageUrls.length - 1);
    openFunetFullscreen(
      context,
      FunetHomeFullscreenPage(
        type: FunetHomeFullscreenType.fusionPhotos,
        target: FunetContentTarget.fromPublication(post),
        initialIndex: safe,
        content: _FusionPhotosGallery(
          post: post,
          imageUrls: imageUrls,
          initialIndex: safe,
        ),
      ),
    );
  }

  @override
  State<FunetHomeFullscreenPage> createState() =>
      _FunetHomeFullscreenPageState();
}

class _FunetHomeFullscreenPageState extends State<FunetHomeFullscreenPage> {
  late final PageController _pageController;
  late int _currentIndex;
  late FunetContentTarget _target;
  var _liked = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _target = _targetFor(widget.initialIndex);
    _liked =
        LocalIntegrityRepository.instance.isLikedBy('local-user', _target.id);
  }

  FunetContentTarget _targetFor(int index) {
    final pages = widget.pageTargets;
    if (pages == null || index < 0 || index >= pages.length) {
      return widget.target;
    }
    return pages[index];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _close() => FunetBackNavigation.pop(context);

  Future<void> _like() async {
    final next = !_liked;
    final result = await LocalIntegrityRepository.instance.intendLike(
      userId: 'local-user',
      contentId: _target.id,
      like: next,
    );
    if (!mounted || !result.accepted) return;
    setState(() {
      _liked =
          LocalIntegrityRepository.instance.isLikedBy('local-user', _target.id);
    });
  }

  void _comment() => FunetInteractions.openComments(context, _target);

  void _share() => FunetInteractions.openShare(context, _target);

  void _download() => FunetInteractions.downloadContent(context, _target);

  Widget _buildReactionBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final spec in FunetReactionCatalog.ordered)
                  _FullscreenReactionButton(
                    icon: FunetReactionCatalog.iconFor(
                      spec.type,
                      active: spec.type == FunetReactionType.like && _liked,
                    ),
                    label: switch (spec.type) {
                      FunetReactionType.like => 'Like',
                      FunetReactionType.comment => 'Commentaire',
                      FunetReactionType.share => 'Partager',
                      FunetReactionType.download => 'Télécharger',
                    },
                    active: spec.type == FunetReactionType.like && _liked,
                    onTap: switch (spec.type) {
                      FunetReactionType.like => _like,
                      FunetReactionType.comment => _comment,
                      FunetReactionType.share => _share,
                      FunetReactionType.download => _download,
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (widget.type) {
      case FunetHomeFullscreenType.shortLive:
        final items = widget.horizontalItems;
        if (items == null || items.isEmpty) return widget.content;
        return PageView.builder(
          key: const Key('short-live-fullscreen-pager'),
          controller: _pageController,
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          onPageChanged: (index) => setState(() {
            _currentIndex = index;
            _target = _targetFor(index);
            _liked = LocalIntegrityRepository.instance
                .isLikedBy('local-user', _target.id);
          }),
          itemBuilder: (context, index) => items[index],
        );

      case FunetHomeFullscreenType.fusionPhotos:
        return widget.content;

      case FunetHomeFullscreenType.photo:
      case FunetHomeFullscreenType.shortVideo:
      case FunetHomeFullscreenType.longVideo:
        return widget.content;

      case FunetHomeFullscreenType.fuTexte:
        return widget.content;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.preserveExistingFullscreen &&
        widget.type == FunetHomeFullscreenType.fuTexte) {
      return widget.content;
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: _buildContent()),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Fermer',
                  onPressed: _close,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          if (widget.type == FunetHomeFullscreenType.shortLive &&
              (widget.horizontalItems?.length ?? 0) > 1)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 16, 16, 0),
                  child: Text(
                    '${_currentIndex + 1}/${widget.horizontalItems!.length}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildReactionBar(),
          ),
        ],
      ),
    );
  }
}

class _FullscreenReactionButton extends StatelessWidget {
  const _FullscreenReactionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFFFF4D6D) : Colors.white,
              size: 26,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortLiveFullscreenBody extends StatelessWidget {
  const _ShortLiveFullscreenBody({required this.clip});

  final FlowClip clip;

  @override
  Widget build(BuildContext context) {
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
          child: Image.network(
            clip.mediaUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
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

class _FusionPhotosGallery extends StatefulWidget {
  const _FusionPhotosGallery({
    required this.post,
    required this.imageUrls,
    required this.initialIndex,
  });

  final Publication post;
  final List<String> imageUrls;
  final int initialIndex;

  @override
  State<_FusionPhotosGallery> createState() => _FusionPhotosGalleryState();
}

class _FusionPhotosGalleryState extends State<_FusionPhotosGallery> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.imageUrls.length - 1);
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.imageUrls.length;
    final caption = widget.post.caption.trim();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 48),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.post.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                Text(
                  '${_index + 1} / $total',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: total,
              onPageChanged: (value) => setState(() => _index = value),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 3,
                  child: Center(
                    child: Image.network(
                      widget.imageUrls[index],
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFF0A1120),
                        child: Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              child: Text(
                caption,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            )
          else
            const SizedBox(height: 88),
        ],
      ),
    );
  }
}
