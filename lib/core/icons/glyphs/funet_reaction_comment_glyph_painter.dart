import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';

/// Bulle de commentaire FUNET.
class FunetReactionCommentGlyphPainter extends CustomPainter {
  const FunetReactionCommentGlyphPainter({
    required this.color,
  });

  final Color color;

  static const double designSize = FunetReactionGlyphTokens.designSize;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawComment(
      canvas,
      size,
      color: color,
      filled: false,
    );
  }

  @override
  bool shouldRepaint(covariant FunetReactionCommentGlyphPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
