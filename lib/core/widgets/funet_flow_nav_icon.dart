import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// FUNET — Flow Navigation Icon
///
/// Actif   → bleu FUNET, capsule pleine + play découpé
/// Inactif → neutre atténué, contour (jamais blanc plein)
class FunetFlowNavIcon extends StatelessWidget {
  const FunetFlowNavIcon({
    super.key,
    this.active = false,
    this.size = 26.0,
  });

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? FunetColors.primary
        : FunetColorRoles.inactiveIconColor;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FunetFlowIconPainter(
          color: color,
          filled: active,
          cutoutColor: FunetColors.background,
        ),
      ),
    );
  }
}

class _FunetFlowIconPainter extends CustomPainter {
  const _FunetFlowIconPainter({
    required this.color,
    required this.filled,
    required this.cutoutColor,
  });

  final Color color;
  final bool filled;
  final Color cutoutColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final left = w * 0.10;
    final top = h * 0.05;
    final right = w * 0.90;
    final bottom = h * 0.95;
    final radius = Radius.circular(w * 0.22);
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, top, right, bottom),
      radius,
    );

    final play = Path();
    final centerX = w * 0.515;
    final centerY = h * 0.50;
    final triangleWidth = w * 0.29;
    final triangleHeight = h * 0.30;
    play.moveTo(
      centerX - triangleWidth * 0.42,
      centerY - triangleHeight * 0.50,
    );
    play.lineTo(centerX + triangleWidth * 0.58, centerY);
    play.lineTo(
      centerX - triangleWidth * 0.42,
      centerY + triangleHeight * 0.50,
    );
    play.close();

    if (filled) {
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawRRect(body, fillPaint);
      canvas.drawPath(
        play,
        Paint()
          ..color = cutoutColor
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
    } else {
      final strokePaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.085
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;
      canvas.drawRRect(body, strokePaint);
      canvas.drawPath(play, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FunetFlowIconPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.filled != filled ||
        oldDelegate.cutoutColor != cutoutColor;
  }
}
