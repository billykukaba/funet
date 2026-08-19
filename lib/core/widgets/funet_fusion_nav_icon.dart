import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Icône Fusion nav FUNET — appel de groupe (3 avatars + combiné).
///
/// Design de référence [GroupCallIcon] : trait arrondi, téléphone en base,
/// trois silhouettes reliées (centre plus grand).
class FunetFusionNavIcon extends StatelessWidget {
  const FunetFusionNavIcon({
    super.key,
    required this.size,
    this.color,
    this.selected = false,
  });

  final double size;
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final resolved = color ??
        (selected
            ? FunetColorRoles.activeIndicator
            : FunetColorRoles.inactiveIconColor.withOpacity(0.72));

    return Opacity(
      opacity: selected ? 1.0 : 0.92,
      child: CustomPaint(
        size: Size(size, size),
        painter: _FunetFusionGroupCallPainter(color: resolved),
      ),
    );
  }
}

class _FunetFusionGroupCallPainter extends CustomPainter {
  _FunetFusionGroupCallPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // 1. Combiné téléphonique (base)
    final phonePath = Path()
      ..moveTo(w * 0.32, h * 0.61)
      ..lineTo(w * 0.44, h * 0.61)
      ..lineTo(w * 0.48, h * 0.66)
      ..lineTo(w * 0.52, h * 0.66)
      ..lineTo(w * 0.56, h * 0.61)
      ..lineTo(w * 0.68, h * 0.61)
      ..cubicTo(w * 0.69, h * 0.64, w * 0.66, h * 0.75, w * 0.50, h * 0.75)
      ..cubicTo(w * 0.34, h * 0.75, w * 0.31, h * 0.64, w * 0.32, h * 0.61)
      ..close();
    canvas.drawPath(phonePath, paint);

    // 2. Liaisons
    final leftLine = Path()
      ..moveTo(w * 0.30, h * 0.53)
      ..cubicTo(w * 0.31, h * 0.58, w * 0.40, h * 0.58, w * 0.40, h * 0.61);
    canvas.drawPath(leftLine, paint);

    canvas.drawLine(
      Offset(w * 0.50, h * 0.46),
      Offset(w * 0.50, h * 0.61),
      paint,
    );

    final rightLine = Path()
      ..moveTo(w * 0.70, h * 0.53)
      ..cubicTo(w * 0.69, h * 0.58, w * 0.60, h * 0.58, w * 0.60, h * 0.61);
    canvas.drawPath(rightLine, paint);

    // 3. Avatars
    _drawAvatar(canvas, paint, Offset(w * 0.30, h * 0.45), w * 0.08);
    _drawAvatar(canvas, paint, Offset(w * 0.50, h * 0.36), w * 0.10);
    _drawAvatar(canvas, paint, Offset(w * 0.70, h * 0.45), w * 0.08);
  }

  void _drawAvatar(Canvas canvas, Paint paint, Offset center, double radius) {
    canvas.drawCircle(center, radius, paint);

    final headRadius = radius * 0.35;
    final headCenter = Offset(center.dx, center.dy - radius * 0.15);
    canvas.drawCircle(headCenter, headRadius, paint);

    final shoulderPath = Path()
      ..moveTo(center.dx - radius * 0.5, center.dy + radius * 0.6)
      ..lineTo(center.dx - radius * 0.5, center.dy + radius * 0.3)
      ..cubicTo(
        center.dx - radius * 0.4,
        center.dy + radius * 0.1,
        center.dx + radius * 0.4,
        center.dy + radius * 0.1,
        center.dx + radius * 0.5,
        center.dy + radius * 0.3,
      )
      ..lineTo(center.dx + radius * 0.5, center.dy + radius * 0.6);

    canvas.drawPath(shoulderPath, paint);
  }

  @override
  bool shouldRepaint(covariant _FunetFusionGroupCallPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
