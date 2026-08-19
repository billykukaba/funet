import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Petite icône JARVIS — **symbole seul** (fond transparent, crop serré).
///
/// Ne jamais afficher `jarvis_icon_*.png` (image marketing complète) dans l’UI.
class JarvisGlyphIcon extends StatelessWidget {
  const JarvisGlyphIcon({
    super.key,
    this.size = 22,
    this.listening = false,
    this.opacity = 1,
  });

  final double size;

  /// État écoute — même glyphe + léger scale (halo géré par l’orb).
  final bool listening;
  final double opacity;

  static const asset = 'assets/branding/jarvis_glyph_inactive.png';

  @override
  Widget build(BuildContext context) {
    final s = listening ? size * 1.06 : size;
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Image.asset(
            asset,
            width: s,
            height: s,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

/// Bouton JARVIS compact (publications / actions locales).
class JarvisGlyphButton extends StatelessWidget {
  const JarvisGlyphButton({
    super.key,
    required this.onPressed,
    this.size = 26,
    this.semanticLabel = 'Jarvis',
    this.tooltip,
    this.opacity = 0.88,
  });

  final VoidCallback? onPressed;
  final double size;
  final String semanticLabel;
  final String? tooltip;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final hit = size < 32 ? 44.0 : size + 14;
    final child = Semantics(
      button: true,
      label: semanticLabel,
      child: FunetPressable(
        onTap: onPressed,
        enabled: onPressed != null,
        scale: FunetMotion.microPressScale,
        child: SizedBox(
          width: hit,
          height: hit,
          child: Center(
            child: JarvisGlyphIcon(size: size, opacity: opacity),
          ),
        ),
      ),
    );
    if (tooltip == null || tooltip!.isEmpty) return child;
    return Tooltip(message: tooltip!, child: child);
  }
}
