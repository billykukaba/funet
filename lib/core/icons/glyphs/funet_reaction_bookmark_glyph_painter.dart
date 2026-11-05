import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';

/// Signet / enregistrement FUNET.
class FunetReactionBookmarkGlyphPainter extends CustomPainter {
  const FunetReactionBookmarkGlyphPainter({
    required this.active,
    required this.color,
  });

  final bool active;
  final Color color;

  static const double designSize = FunetReactionGlyphTokens.designSize;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawBookmark(
      canvas,
      size,
      color: color,
      filled: active,
    );
  }

  @override
  bool shouldRepaint(covariant FunetReactionBookmarkGlyphPainter oldDelegate) {
    return oldDelegate.active != active || oldDelegate.color != color;
  }
}
