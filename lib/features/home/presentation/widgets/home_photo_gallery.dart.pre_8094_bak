import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Fusion de photos — jusqu'à 3 visibles, swipe pour les suivantes.
class HomePhotoGallery extends StatefulWidget {
  const HomePhotoGallery({
    super.key,
    required this.imageUrls,
    this.borderRadius = FunetRadius.image,
    this.spacing = 4,
    this.onOpen,
  });

  final List<String> imageUrls;
  final double borderRadius;
  final double spacing;
  final VoidCallback? onOpen;

  @override
  State<HomePhotoGallery> createState() => _HomePhotoGalleryState();
}

class _HomePhotoGalleryState extends State<HomePhotoGallery> {
  late final ScrollController _controller;
  bool _canScrollMore = false;
  bool _dragging = false;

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
                      return GestureDetector(
                        onTap: () {
                          if (_dragging) return;
                          widget.onOpen?.call();
                        },
                        child: SizedBox(
                          width: slotWidth,
                          height: constraints.maxHeight,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              urls[index],
                              fit: BoxFit.cover,
                              width: slotWidth,
                              height: constraints.maxHeight,
                            ),
                          ),
                        ),
                      );
                    },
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
                              color: FunetColors.cyan.withOpacity(0.55),
                            ),
                          ),
                          child: FunetIcon(
                            FunetSymbols.chevronRight,
                            size: 20,
                            color: FunetColors.cyan.withOpacity(0.95),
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
