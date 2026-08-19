import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Icône Classement FUNET — podium + 3 étoiles.
///
/// Design de référence [RankingIcon] : barres 2ᵉ / 1ᵉʳ / 3ᵉ + étoiles.
class FunetRankingNavIcon extends StatelessWidget {
  const FunetRankingNavIcon({
    super.key,
    required this.size,
    this.color,
    this.selected = false,
    this.filled,
  });

  final double size;
  final Color? color;
  final bool selected;

  /// `null` → rempli si sélectionné, outline sinon.
  final bool? filled;

  @override
  Widget build(BuildContext context) {
    final resolved = color ??
        (selected
            ? FunetColorRoles.activeIndicator
            : FunetColorRoles.inactiveIconColor.withOpacity(0.72));
    final isFilled = filled ?? selected;

    return Opacity(
      opacity: selected ? 1.0 : 0.92,
      child: CustomPaint(
        size: Size(size, size),
        painter: _FunetRankingPainter(
          isFilled: isFilled,
          color: resolved,
        ),
      ),
    );
  }
}

class _FunetRankingPainter extends CustomPainter {
  _FunetRankingPainter({required this.isFilled, required this.color});

  final bool isFilled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = isFilled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    final baseLineY = h * 0.75;
    final barW = w * 0.14;
    final gap = w * 0.05;
    final centerX = (w - barW) / 2;

    final centerBar =
        Rect.fromLTWH(centerX, h * 0.45, barW, baseLineY - h * 0.45);
    final leftBar =
        Rect.fromLTWH(centerX - barW - gap, h * 0.54, barW, baseLineY - h * 0.54);
    final rightBar =
        Rect.fromLTWH(centerX + barW + gap, h * 0.54, barW, baseLineY - h * 0.54);

    if (isFilled) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(leftBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(centerBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rightBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.1, baseLineY, w * 0.8, h * 0.06),
          const Radius.circular(2),
        ),
        paint,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(leftBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(centerBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rightBar, Radius.circular(barW * 0.12)),
        paint,
      );
      canvas.drawLine(
        Offset(w * 0.1, baseLineY),
        Offset(w * 0.9, baseLineY),
        paint,
      );
    }

    _drawStar(canvas, paint, Offset(w * 0.5, h * 0.30), w * 0.10);
    _drawStar(canvas, paint, Offset(w * 0.23, h * 0.40), w * 0.07);
    _drawStar(canvas, paint, Offset(w * 0.77, h * 0.40), w * 0.07);
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    const points = 5;
    const angle = math.pi / points;
    const startAngle = -math.pi / 2;

    for (var i = 0; i < 2 * points; i++) {
      final r = (i % 2 == 0) ? radius : radius * 0.45;
      final a = i * angle + startAngle;
      final x = center.dx + r * math.cos(a);
      final y = center.dy + r * math.sin(a);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FunetRankingPainter oldDelegate) {
    return oldDelegate.isFilled != isFilled || oldDelegate.color != color;
  }
}
