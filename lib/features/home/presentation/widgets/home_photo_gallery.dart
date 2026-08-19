import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_hero_tags.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Fusion de photos — jusqu'à 3 visibles, swipe pour les suivantes (Module 7).
class HomePhotoGallery extends StatefulWidget {
  const HomePhotoGallery({
    super.key,
    required this.imageUrls,
    this.borderRadius = FunetRadius.image,
    this.spacing = 4,
    this.onOpen,
    this.onOpenIndex,
    this.publicationId,
  });

  final List<String> imageUrls;
  final double borderRadius;
  final double spacing;

  /// Compat — ouverture sans index.
  final VoidCallback? onOpen;

  /// Ouverture immersive indexée (prioritaire si fourni).
  final ValueChanged<int>? onOpenIndex;

  /// Pour Hero tags par index.
  final String? publicationId;

  @override
  State<HomePhotoGallery> createState() => _HomePhotoGalleryState();
}

class _HomePhotoGalleryState extends State<HomePhotoGallery> {
  late final ScrollController _controller;
  bool _canScrollMore = false;
  bool _dragging = false;
  int _visibleHint = 0;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController()..addListener(_updateCanScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateCanScroll());
  }

  @override
  void dispose() {
    _controller.removeListener(_updateCanScroll);
    _controller.dispose();
    super.dispose();
  }

  void _updateCanScroll() {
    if (!_controller.hasClients) return;
    final more = _controller.position.maxScrollExtent > 4 &&
        _controller.offset < _controller.position.maxScrollExtent - 8;
    if (more != _canScrollMore) {
      setState(() => _canScrollMore = more);
    }
    final urls = widget.imageUrls;
    if (urls.length <= 1) return;
    // Estimate first visible index from scroll offset (slot ~1/3 width).
    final maxW = _controller.position.viewportDimension;
    final slot = (maxW - widget.spacing * 2) / 3;
    final idx = (slot <= 0)
        ? 0
        : (_controller.offset / (slot + widget.spacing))
            .round()
            .clamp(0, urls.length - 1);
    if (idx != _visibleHint) {
      setState(() => _visibleHint = idx);
    }
  }

  void _openAt(int index) {
    if (_dragging) return;
    if (widget.onOpenIndex != null) {
      widget.onOpenIndex!(index);
      return;
    }
    widget.onOpen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.imageUrls.isEmpty
        ? <String>['']
        : List<String>.from(widget.imageUrls);

    return AspectRatio(
      aspectRatio: 10 / 5,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth = (constraints.maxWidth - widget.spacing * 2) / 3;

          return ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollStartNotification) {
                      _dragging = true;
                    } else if (notification is ScrollEndNotification) {
                      Future.microtask(() => _dragging = false);
                    }
                    return false;
                  },
                  child: ListView.separated(
                    controller: _controller,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: urls.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(width: widget.spacing),
                    itemBuilder: (context, index) {
                      Widget image = Image.network(
                        urls[index],
                        fit: BoxFit.cover,
                        width: slotWidth,
                        height: constraints.maxHeight,
                        filterQuality: FilterQuality.medium,
                      );

                      final pubId = widget.publicationId;
                      if (pubId != null && pubId.isNotEmpty) {
                        image = Hero(
                          tag: FunetHeroTags.media(pubId, index: index),
                          child: Material(
                            type: MaterialType.transparency,
                            child: image,
                          ),
                        );
                      }

                      return GestureDetector(
                        onTap: () => _openAt(index),
                        child: SizedBox(
                          width: slotWidth,
                          height: constraints.maxHeight,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: image,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (urls.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: _GalleryDots(
                      count: urls.length.clamp(1, 8),
                      active: _visibleHint.clamp(0, urls.length - 1),
                    ),
                  ),
                if (urls.length > 3 && _canScrollMore)
                  Positioned(
                    right: 6,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withOpacity(0.55),
                            border: Border.all(
                              color: FunetColorRoles.neutralBorder,
                            ),
                          ),
                          child: FunetIcon(
                            FunetSymbols.chevronRight,
                            size: 20,
                            color: FunetColorRoles.onPrimaryAction,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _GalleryDots extends StatelessWidget {
  const _GalleryDots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: reduce ? Duration.zero : FunetMotion.fast,
            curve: FunetMotion.enterCurve,
            width: i == active ? 14 : 5,
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: i == active
                  ? Colors.white.withOpacity(0.92)
                  : Colors.white.withOpacity(0.35),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
