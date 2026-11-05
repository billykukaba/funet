import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';

/// Icône Plus des publications FUNET.
///
/// Trois points horizontaux, sans trait de liaison.
/// Le cercle de Flow reste la responsabilité du parent.
class FunetMoreIcon extends StatelessWidget {
  const FunetMoreIcon({
    super.key,
    this.size = FunetReactionGlyphGeometry.canvas,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: FunetMoreIconPainter(resolvedColor),
      ),
    );
  }
}

/// Painter public afin de permettre les tests ciblés du dessin.
class FunetMoreIconPainter extends CustomPainter {
  const FunetMoreIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawMore(canvas, size, color: color);
  }

  @override
  bool shouldRepaint(covariant FunetMoreIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
