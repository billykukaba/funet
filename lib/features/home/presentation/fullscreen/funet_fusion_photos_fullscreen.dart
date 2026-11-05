import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_home_fullscreen_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_four_photo_fusion_geometry.dart';

/// Vue plein écran d’une Fusion Photos Home (une seule publication).
///
/// - Home limite l’affichage à 5 photos + badge ;
/// - ici **toutes** les photos de la Fusion sont accessibles ;
/// - navigation horizontale via [PageView] ;
/// - flèche retour (dans [FunetHomeFullscreenPage]) → fermeture → Home.
class FunetFusionPhotosFullscreenPage extends StatefulWidget {
  const FunetFusionPhotosFullscreenPage({
    super.key,
    required this.post,
    required this.imageUrls,
    this.initialIndex = 0,
  });

  final Publication post;
  final List<String> imageUrls;
  final int initialIndex;

  static void open(
    BuildContext context, {
    required Publication post,
    required List<String> imageUrls,
    int initialIndex = 0,
  }) {
    if (imageUrls.isEmpty) return;
    final safeIndex = initialIndex.clamp(0, imageUrls.length - 1);
    openFunetFullscreen(
      context,
      FunetFusionPhotosFullscreenPage(
        post: post,
        imageUrls: imageUrls,
        initialIndex: safeIndex,
      ),
    );
  }

  @override
  State<FunetFusionPhotosFullscreenPage> createState() =>
      _FunetFusionPhotosFullscreenPageState();
}

class _FunetFusionPhotosFullscreenPageState
    extends State<FunetFusionPhotosFullscreenPage> {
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

  void _showPhoto(int index) {
    final last = widget.imageUrls.length - 1;
    final safe = index.clamp(0, last);
    _controller.animateToPage(
      safe,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Widget _photo(int index, {required BoxFit fit}) {
    return Image.network(
      widget.imageUrls[index],
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Color(0xFF0A1120),
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 48,
            ),
          ),
        );
      },
    );
  }

  /// Aperçu composition 4 photos (tap → page correspondante).
  Widget _fourPhotoComposition() {
    return FunetFourPhotoGrid(
      photos: [
        for (var i = 0; i < 4; i++)
          GestureDetector(
            onTap: () => _showPhoto(i),
            child: _photo(i, fit: BoxFit.cover),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.imageUrls.length;
    final caption = widget.post.caption.trim();
    final showFourComposition = total == 4;

    return FunetHomeFullscreenPage(
      type: FunetHomeFullscreenType.fusionPhotos,
      target: FunetContentTarget.fromPublication(widget.post),
      initialIndex: widget.initialIndex,
      content: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(52, 8, 12, 8),
              child: Row(
                children: [
                  FunetAvatar(
                    imageUrl: widget.post.authorAvatar,
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          key: const Key('fusion-photo-position'),
                          '${_index + 1} / $total',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.65),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (showFourComposition)
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: _fourPhotoComposition(),
                ),
              ),
            Expanded(
              flex: showFourComposition ? 6 : 1,
              child: PageView.builder(
                key: const Key('fusion-photo-pager'),
                controller: _controller,
                itemCount: total,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    minScale: 1,
                    maxScale: 3,
                    child: Center(
                      child: _photo(index, fit: BoxFit.contain),
                    ),
                  );
                },
              ),
            ),
            if (caption.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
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
              const SizedBox(height: 96),
          ],
        ),
      ),
    );
  }
}
