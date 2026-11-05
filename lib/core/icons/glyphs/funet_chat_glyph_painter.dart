import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';

/// Painter — glyphe Chat FUNET (bulle + queue bas-gauche + 3 points).
///
/// Grille de design 48×48, mise à l’échelle du conteneur.
/// Géométrie identique actif / inactif.
class FunetChatGlyphPainter extends CustomPainter {
  const FunetChatGlyphPainter({
    required this.active,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeDotColor,
    required this.inactiveDotColor,
    this.strokeWidth,
  });

  final bool active;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeDotColor;
  final Color inactiveDotColor;

  /// Stroke en coordonnées design (48). Si null → ratio Icon System.
  final double? strokeWidth;

  static const double designSize = 48.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final scale = math.min(
      size.width / designSize,
      size.height / designSize,
    );

    // Centrage optique : léger biais haut pour compenser la queue bas-gauche.
    final dx = (size.width - designSize * scale) / 2;
    final dy = (size.height - designSize * scale) / 2 - (size.height * 0.02);

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    final mainColor = active ? activeColor : inactiveColor;
    final dotColor = active ? activeDotColor : inactiveDotColor;
    final resolvedStroke =
        strokeWidth ?? (designSize * FunetIconTokens.iconStrokeWidthRatio);

    final bubblePath = _buildBubblePath();

    if (active) {
      canvas.drawPath(
        bubblePath,
        Paint()
          ..color = mainColor
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
    } else {
      canvas.drawPath(
        bubblePath,
        Paint()
          ..color = mainColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = resolvedStroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
    }

    _paintDots(canvas, dotColor);
    canvas.restore();
  }

  /// Grande bulle horizontale + queue intégrée bas-gauche.
  Path _buildBubblePath() {
    final path = Path();

    path.moveTo(12.0, 5.0);
    path.lineTo(36.0, 5.0);
    path.cubicTo(40.9, 5.0, 44.0, 8.2, 44.0, 13.0);
    path.lineTo(44.0, 28.5);
    path.cubicTo(44.0, 33.2, 40.8, 36.0, 36.0, 36.0);
    path.lineTo(24.0, 36.0);
    path.cubicTo(21.5, 36.0, 20.0, 37.2, 18.0, 38.7);
    path.cubicTo(14.2, 41.7, 10.0, 43.9, 7.0, 44.0);
    path.cubicTo(8.4, 41.0, 10.2, 38.2, 10.8, 36.0);
    path.cubicTo(7.0, 35.0, 5.0, 31.8, 5.0, 27.5);
    path.lineTo(5.0, 13.0);
    path.cubicTo(5.0, 8.2, 8.2, 5.0, 12.0, 5.0);
    path.close();

    return path;
  }

  void _paintDots(Canvas canvas, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    const dotRadius = 2.65;
    const dots = <Offset>[
      Offset(17.0, 20.5),
      Offset(24.0, 20.5),
      Offset(31.0, 20.5),
    ];

    for (final center in dots) {
      canvas.drawCircle(center, dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant FunetChatGlyphPainter oldDelegate) {
    return oldDelegate.active != active ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.activeDotColor != activeDotColor ||
        oldDelegate.inactiveDotColor != inactiveDotColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
