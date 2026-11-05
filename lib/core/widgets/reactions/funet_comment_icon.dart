import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';

/// Icône Commentaire officielle de FUNET.
///
/// Bulle de commentaire vide. Pas de cercle : Flow le dessine.
class FunetCommentIcon extends StatelessWidget {
  const FunetCommentIcon({
    super.key,
    this.size = FunetReactionGlyphGeometry.canvas,
    this.color,
    this.isActive = false,
    this.activeColor,
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
  });

  final double size;
  final Color? color;
  final bool isActive;
  final Color? activeColor;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final resolved = isActive
        ? (activeColor ?? color ?? Theme.of(context).colorScheme.primary)
        : (color ?? Theme.of(context).colorScheme.onSurface);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: FunetCommentIconPainter(
          color: resolved,
          strokeWidth: strokeWidth,
          isActive: isActive,
        ),
      ),
    );
  }
}

class FunetCommentIconPainter extends CustomPainter {
  const FunetCommentIconPainter({
    required this.color,
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
    this.isActive = false,
  });

  final Color color;
  final double strokeWidth;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawComment(
      canvas,
      size,
      color: color,
      filled: isActive,
      strokeWidth: strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant FunetCommentIconPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isActive != isActive;
  }
}
