import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Fullscreen photo — continuité Hero depuis le feed (Module 7).
///
/// Supporte une image unique ou une galerie (swipe + indicateur discret).
class FunetMediaViewerPage extends StatefulWidget {
  const FunetMediaViewerPage({
    super.key,
    required this.imageUrls,
    required this.heroTagForIndex,
    this.initialIndex = 0,
  });

  final List<String> imageUrls;
  final Object Function(int index) heroTagForIndex;
  final int initialIndex;

  /// Compat API Home — une seule image + tag.
  static Future<void> open(
    BuildContext context, {
    required String imageUrl,
    required Object heroTag,
    List<String>? imageUrls,
    int initialIndex = 0,
    Object Function(int index)? heroTagForIndex,
  }) {
    final urls = imageUrls ?? [imageUrl];
    final safeIndex = initialIndex.clamp(0, urls.length - 1);
    return openFunetMedia(
      context,
      FunetMediaViewerPage(
        imageUrls: urls,
        initialIndex: safeIndex,
        heroTagForIndex: heroTagForIndex ??
            (i) => i == safeIndex ? heroTag : Object(),
      ),
    );
  }

  @override
  State<FunetMediaViewerPage> createState() => _FunetMediaViewerPageState();
}

class _FunetMediaViewerPageState extends State<FunetMediaViewerPage> {
  late final PageController _pages;
  late final TransformationController _transform;
  late int _index;
  var _zoomed = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.imageUrls.length - 1);
    _pages = PageController(initialPage: _index);
    _transform = TransformationController();
  }

  @override
  void dispose() {
    _pages.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
    _zoomed = false;
  }

  void _close() {
    _resetZoom();
    Navigator.of(context).maybePop();
  }

  void _onDoubleTap() {
    if (FunetMotion.reduce(context)) return;
    setState(() {
      if (_zoomed) {
        _resetZoom();
      } else {
        _zoomed = true;
        // Zoom centré discret (~1.8×).
        _transform.value = Matrix4.identity()
          ..translate(-80.0, -80.0)
          ..scale(1.8);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls;
    final multi = urls.length > 1;
    final reduce = FunetMotion.reduce(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: _close,
            behavior: HitTestBehavior.opaque,
            child: const ColoredBox(color: Colors.transparent),
          ),
          Center(
            child: PageView.builder(
              controller: _pages,
              itemCount: urls.length,
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const BouncingScrollPhysics(),
              onPageChanged: (i) {
                setState(() {
                  _index = i;
                  _resetZoom();
                });
              },
              itemBuilder: (context, i) {
                Widget image = Image.network(
                  urls[i],
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                );

                image = InteractiveViewer(
                  transformationController: i == _index ? _transform : null,
                  minScale: 1,
                  maxScale: 3,
                  onInteractionEnd: (_) {
                    final scale = _transform.value.getMaxScaleOnAxis();
                    _zoomed = scale > 1.05;
                  },
                  child: image,
                );

                image = GestureDetector(
                  onDoubleTap: i == _index ? _onDoubleTap : null,
                  child: image,
                );

                // Hero uniquement sur l’index d’ouverture (continuité feed → viewer).
                if (!reduce && i == widget.initialIndex) {
                  image = Hero(
                    tag: widget.heroTagForIndex(i),
                    child: Material(
                      type: MaterialType.transparency,
                      child: image,
                    ),
                  );
                }

                return image;
              },
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      tooltip: 'Fermer',
                      onPressed: _close,
                      icon: FunetIcon(
                        FunetSymbols.close,
                        color: FunetColorRoles.textPrimary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                if (multi)
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: AnimatedSwitcher(
                        duration: FunetMotion.duration(context, FunetMotion.fast),
                        child: DecoratedBox(
                          key: ValueKey(_index),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              '${_index + 1} / ${urls.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
