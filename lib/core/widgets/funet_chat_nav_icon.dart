import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// ===============================================================
/// FUNET — CHAT NAVIGATION ICON
/// ===============================================================
///
/// Actif   → bleu FUNET, enveloppe pleine
/// Inactif → neutre atténué, contour (jamais blanc plein)
/// ===============================================================
class FunetChatNavIcon extends StatelessWidget {
  const FunetChatNavIcon({
    super.key,
    this.active = false,
    this.width = 27.0,
    this.height = 23.0,
  });

  final bool active;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = active
        ? FunetColors.primary
        : FunetColorRoles.inactiveIconColor;

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _FunetChatIconPainter(
          color: color,
          filled: active,
        ),
      ),
    );
  }
}

class _FunetChatIconPainter extends CustomPainter {
  const _FunetChatIconPainter({
    required this.color,
    required this.filled,
  });

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    const left = 1.0;
    const top = 1.0;
    final right = w - 1.0;
    final bottom = h - 1.0;
    const radius = 4.8;

    final envelope = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, top, right, bottom),
      const Radius.circular(radius),
    );

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    if (filled) {
      canvas.drawRRect(envelope, fillPaint);
    } else {
      canvas.drawRRect(envelope, strokePaint);
    }

    final centerX = w * 0.50;
    final foldY = h * 0.66;

    // Plis : en actif, découpe sombre pour garder le V visible.
    final creasePaint = filled
        ? (Paint()
          ..color = FunetColors.background
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..isAntiAlias = true)
        : strokePaint;

    final upperLeft = Path()
      ..moveTo(left + 0.8, top + 0.8)
      ..lineTo(centerX, foldY);
    canvas.drawPath(upperLeft, creasePaint);

    final upperRight = Path()
      ..moveTo(right - 0.8, top + 0.8)
      ..lineTo(centerX, foldY);
    canvas.drawPath(upperRight, creasePaint);

    if (!filled) {
      final lowerLeft = Path()
        ..moveTo(left + 0.8, bottom - 0.8)
        ..lineTo(centerX - 0.2, foldY);
      canvas.drawPath(lowerLeft, strokePaint);

      final lowerRight = Path()
        ..moveTo(right - 0.8, bottom - 0.8)
        ..lineTo(centerX + 0.2, foldY);
      canvas.drawPath(lowerRight, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FunetChatIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.filled != filled;
  }
}
