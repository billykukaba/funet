import 'package:flutter/material.dart';

/// Icône Tendance — barres croissantes + flèche montante (outline / filled).
/// Géométrie calquée sur la référence fournie (proportions conservées).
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
    return Semantics(
      label: 'Tendance',
      child: CustomPaint(
        size: Size.square(size),
        painter: _FunetTendanceIconPainter(
          color: color ?? Theme.of(context).colorScheme.onSurface,
          filled: filled,
        ),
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
    final w = size.width;
    final h = size.height;
    final stroke = (w * 0.09).clamp(1.5, 2.8);

    // Trois barres croissantes (gauche → droite), coins légèrement arrondis.
    final baseY = h * 0.88;
    final barW = w * 0.155;
    final gap = w * 0.055;
    final startX = w * 0.12;
    final heights = [h * 0.28, h * 0.44, h * 0.60];

    if (filled) {
      final fill = Paint()..color = color;
      for (var i = 0; i < 3; i++) {
        final x = startX + i * (barW + gap);
        final barH = heights[i];
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseY - barH, barW, barH),
          Radius.circular(barW * 0.12),
        );
        canvas.drawRRect(rect, fill);
      }
    } else {
      final outline = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (var i = 0; i < 3; i++) {
        final x = startX + i * (barW + gap);
        final barH = heights[i];
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseY - barH, barW, barH),
          Radius.circular(barW * 0.12),
        );
        canvas.drawRRect(rect, outline);
      }
    }

    // Flèche en « marches » : monte, plateau, remonte (référence).
    final arrow = Path()
      ..moveTo(w * 0.14, h * 0.52)
      ..lineTo(w * 0.34, h * 0.32)
      ..lineTo(w * 0.46, h * 0.40)
      ..lineTo(w * 0.70, h * 0.16);

    final arrowStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * (filled ? 1.35 : 1.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(arrow, arrowStroke);

    // Tête triangulaire (pointe haut-droite).
    final tip = Offset(w * 0.78, h * 0.10);
    final head = Path()
      ..moveTo(tip.dx - w * 0.14, tip.dy + h * 0.06)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - w * 0.05, tip.dy + h * 0.15)
      ..close();

    if (filled) {
      canvas.drawPath(head, Paint()..color = color);
      // Relie le trait à la tête.
      canvas.drawLine(
        Offset(w * 0.70, h * 0.16),
        Offset(tip.dx - w * 0.06, tip.dy + h * 0.08),
        arrowStroke,
      );
    } else {
      canvas.drawPath(
        head,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawLine(
        Offset(w * 0.70, h * 0.16),
        Offset(tip.dx - w * 0.06, tip.dy + h * 0.08),
        arrowStroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FunetTendanceIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.filled != filled;
  }
}
