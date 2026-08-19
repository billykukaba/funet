import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Fullscreen photo — continuité Hero depuis le feed (structure publication intacte).
class FunetMediaViewerPage extends StatelessWidget {
  const FunetMediaViewerPage({
    super.key,
    required this.imageUrl,
    required this.heroTag,
  });

  final String imageUrl;
  final Object heroTag;

  static Future<void> open(
    BuildContext context, {
    required String imageUrl,
    required Object heroTag,
  }) {
    return openFunetMedia(
      context,
      FunetMediaViewerPage(imageUrl: imageUrl, heroTag: heroTag),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).maybePop(),
            behavior: HitTestBehavior.opaque,
            child: const ColoredBox(color: Colors.transparent),
          ),
          Center(
            child: Hero(
              tag: heroTag,
              child: Material(
                type: MaterialType.transparency,
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 3,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: FunetIcon(
                    FunetSymbols.close,
                    color: FunetColorRoles.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          if (FunetMotion.reduce(context))
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}
