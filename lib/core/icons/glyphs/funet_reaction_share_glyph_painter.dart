import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';

/// Avion de partage — le tracé commun est la flèche courbe.
class FunetReactionShareGlyphPainter extends CustomPainter {
  const FunetReactionShareGlyphPainter({
    required this.color,
  });

  final Color color;

  static const double designSize = FunetReactionGlyphTokens.designSize;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawShare(canvas, size, color: color);
  }

  @override
  bool shouldRepaint(covariant FunetReactionShareGlyphPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
