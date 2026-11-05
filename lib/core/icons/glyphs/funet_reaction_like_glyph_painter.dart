import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';

/// Cœur FUNET — même path outline / fill.
class FunetReactionLikeGlyphPainter extends CustomPainter {
  const FunetReactionLikeGlyphPainter({
    required this.active,
    required this.color,
  });

  final bool active;
  final Color color;

  static const double designSize = FunetReactionGlyphTokens.designSize;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawLike(
      canvas,
      size,
      color: color,
      filled: active,
    );
  }

  @override
  bool shouldRepaint(covariant FunetReactionLikeGlyphPainter oldDelegate) {
    return oldDelegate.active != active || oldDelegate.color != color;
  }
}
