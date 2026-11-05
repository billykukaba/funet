import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';

/// Trois points horizontaux FUNET.
class FunetReactionMoreGlyphPainter extends CustomPainter {
  const FunetReactionMoreGlyphPainter({
    required this.color,
  });

  final Color color;

  static const double designSize = FunetReactionGlyphTokens.designSize;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawMore(canvas, size, color: color);
  }

  @override
  bool shouldRepaint(covariant FunetReactionMoreGlyphPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
