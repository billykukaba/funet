import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/vision/funet_space_theme_store.dart';

/// Fond personnalisable derrière le contenu — s’adapte à la messagerie.
///
/// Si [conversationId] est fourni, le thème de conversation prime sur le
/// thème Chat global (sans modifier les autres espaces).
class FunetBackgroundLayer extends StatelessWidget {
  const FunetBackgroundLayer({
    super.key,
    required this.scope,
    required this.child,
    this.conversationId,
  });

  final FunetBackgroundScope scope;
  final Widget child;

  /// Thème indépendant par conversation (Chat uniquement).
  final String? conversationId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        FunetBackgroundStore.instance,
        FunetSpaceThemeStore.instance,
      ]),
      builder: (context, _) {
        final cfg = conversationId != null && conversationId!.isNotEmpty
            ? FunetSpaceThemeStore.instance
                .resolvedConversationBackground(conversationId!)
            : FunetBackgroundStore.instance.resolved(scope);
        return Stack(
          fit: StackFit.expand,
          children: [
            _BackgroundVisual(config: cfg),
            child,
          ],
        );
      },
    );
  }
}

class _BackgroundVisual extends StatelessWidget {
  const _BackgroundVisual({required this.config});

  final FunetBackgroundConfig config;

  @override
  Widget build(BuildContext context) {
    final scrim = config.scrimOpacity.clamp(0.0, 0.85);
    Widget layer;

    if (config.customImageBytes != null) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: MemoryImage(config.customImageBytes!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(scrim),
              BlendMode.darken,
            ),
          ),
        ),
      );
    } else if (config.wallpaperUrl != null) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(config.wallpaperUrl!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(scrim),
              BlendMode.darken,
            ),
          ),
        ),
      );
    } else if (config.kind == FunetBackgroundKind.video &&
        config.videoUrl != null &&
        config.videoUrl!.isNotEmpty) {
      // Placeholder immersif jusqu’au branchement d’un lecteur vidéo.
      layer = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FunetColors.background,
              Color.lerp(FunetColors.background, FunetColors.funetBlue, 0.25)!,
            ],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.videocam_outlined,
            size: 48,
            color: Colors.white.withOpacity(0.15),
          ),
        ),
      );
    } else if (config.gradientColors != null &&
        config.gradientColors!.length >= 2) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: config.gradientColors!,
          ),
        ),
      );
    } else {
      final base = config.solidColor ?? FunetColors.background;
      layer = DecoratedBox(
        decoration: BoxDecoration(
          color: base,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              base,
              Color.lerp(base, Colors.black, 0.35) ?? FunetColors.background,
            ],
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        layer,
        // Voile doux pour garder les bulles / noms lisibles sur tout fond.
        if (config.kind == FunetBackgroundKind.image ||
            config.kind == FunetBackgroundKind.video ||
            (config.customImageBytes != null) ||
            (config.wallpaperUrl != null))
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.18),
                  Colors.transparent,
                  Colors.black.withOpacity(0.28),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.55),
              radius: 1.15,
              colors: [
                Colors.white.withOpacity(0.04),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
