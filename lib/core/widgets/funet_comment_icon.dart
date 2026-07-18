import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Instagram-style DM / paper-plane icon for comment reactions only.
class FunetCommentGlyph extends StatelessWidget {
  const FunetCommentGlyph({
    super.key,
    this.size = 22,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.12,
      child: CustomPaint(
        size: Size(size, size),
        painter: _FunetCommentPainter(
          color: color ?? FunetColors.white,
          strokeWidth: size * 0.078,
        ),
      ),
    );
  }
}

class _FunetCommentPainter extends CustomPainter {
  _FunetCommentPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final plane = Path()
      ..moveTo(w * 0.12, h * 0.82)
      ..lineTo(w * 0.88, h * 0.48)
      ..lineTo(w * 0.12, h * 0.18)
      ..lineTo(w * 0.22, h * 0.48)
      ..lineTo(w * 0.68, h * 0.52)
      ..lineTo(w * 0.22, h * 0.54)
      ..close();

    canvas.drawPath(plane, stroke);
  }

  @override
  bool shouldRepaint(covariant _FunetCommentPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
