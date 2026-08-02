import 'package:flutter/material.dart';

/// Icône Tendance FUNET — barres + flèche montante (style outline/filled).
class FunetTendanceIcon extends StatelessWidget {
  const FunetTendanceIcon({
    super.key,
    this.size = 28,
    this.color,
    this.filled = false,
  });

  final double size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FunetTendanceIconPainter(
        color: color ?? Theme.of(context).colorScheme.primary,
        filled: filled,
      ),
    );
  }
}

class _FunetTendanceIconPainter extends CustomPainter {
  _FunetTendanceIconPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.075;
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final baseY = h * 0.78;
    final barW = w * 0.14;
    final gap = w * 0.06;

    final bars = [
      (x: w * 0.12, height: h * 0.22),
      (x: w * 0.12 + barW + gap, height: h * 0.38),
      (x: w * 0.12 + (barW + gap) * 2, height: h * 0.54),
    ];

    for (final bar in bars) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bar.x, baseY - bar.height, barW, bar.height),
        Radius.circular(barW * 0.22),
      );
      if (filled) {
        canvas.drawRRect(rect, fillPaint);
      } else {
        canvas.drawRRect(rect, outline);
      }
    }

    final arrowPath = Path()
      ..moveTo(w * 0.52, h * 0.62)
      ..lineTo(w * 0.62, h * 0.52)
      ..lineTo(w * 0.72, h * 0.52)
      ..lineTo(w * 0.72, h * 0.42)
      ..lineTo(w * 0.88, h * 0.58)
      ..lineTo(w * 0.72, h * 0.74)
      ..lineTo(w * 0.72, h * 0.64)
      ..lineTo(w * 0.62, h * 0.64)
      ..close();

    if (filled) {
      canvas.drawPath(arrowPath, fillPaint);
    } else {
      canvas.drawPath(arrowPath, outline);
    }
  }

  @override
  bool shouldRepaint(covariant _FunetTendanceIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.filled != filled;
  }
}
