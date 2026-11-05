import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';

/// Icône Partage officielle de FUNET.
///
/// Flèche de partage, tige courbe, pointe vers le haut à droite.
/// Home : icône seule. Flow : le cercle est dessiné par le parent.
class FunetShareIcon extends StatelessWidget {
  const FunetShareIcon({
    super.key,
    this.size = FunetReactionGlyphGeometry.canvas,
    this.color,
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
  });

  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final Color resolvedColor =
        color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: FunetShareIconPainter(
          color: resolvedColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

/// Painter public afin de permettre les tests ciblés du dessin.
class FunetShareIconPainter extends CustomPainter {
  const FunetShareIconPainter({
    required this.color,
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawShare(
      canvas,
      size,
      color: color,
      strokeWidth: strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant FunetShareIconPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
