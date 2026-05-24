import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// User-customizable background behind feature content.
class FunetBackgroundLayer extends StatelessWidget {
  const FunetBackgroundLayer({
    super.key,
    required this.scope,
    required this.child,
  });

  final FunetBackgroundScope scope;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetBackgroundStore.instance,
      builder: (context, _) {
        final cfg = FunetBackgroundStore.instance.resolved(scope);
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
    final base = config.solidColor ?? FunetColors.background;

    Widget layer = DecoratedBox(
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

    if (config.customImageBytes != null) {
      layer = DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: MemoryImage(config.customImageBytes!),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.45),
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
              Colors.black.withOpacity(0.5),
              BlendMode.darken,
            ),
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        layer,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.6),
              radius: 1.2,
              colors: [
                FunetColors.gold.withOpacity(0.06),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}
