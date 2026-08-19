import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Icône Chat nav FUNET — bulle remplie + 3 points (message).
///
/// Design de référence [MessageIconPainter] : coin arrondi, pointe bas-droite,
/// trois points contrastés au centre.
class FunetChatNavIcon extends StatelessWidget {
  const FunetChatNavIcon({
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
        painter: MessageIconPainter(
          color: resolved,
          dotColor: Colors.white,
        ),
      ),
    );
  }
}

/// Bulle message remplie + pointe + trois points.
class MessageIconPainter extends CustomPainter {
  MessageIconPainter({
    required this.color,
    this.dotColor = Colors.white,
  });

  final Color color;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    final width = size.width;
    final height = size.height;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height * 0.85),
      Radius.circular(width * 0.28),
    );
    path.addRRect(rrect);

    final tailPath = Path()
      ..moveTo(width * 0.50, height * 0.85)
      ..quadraticBezierTo(
        width * 0.60,
        height * 0.95,
        width * 0.68,
        height * 0.98,
      )
      ..quadraticBezierTo(
        width * 0.65,
        height * 0.90,
        width * 0.62,
        height * 0.85,
      )
      ..close();

    path.addPath(tailPath, Offset.zero);
    canvas.drawPath(path, paint);

    final whitePaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final centerY = height * 0.425;
    final radius = width * 0.065;
    final spacing = width * 0.22;

    canvas.drawCircle(
      Offset(width * 0.5 - spacing, centerY),
      radius,
      whitePaint,
    );
    canvas.drawCircle(Offset(width * 0.5, centerY), radius, whitePaint);
    canvas.drawCircle(
      Offset(width * 0.5 + spacing, centerY),
      radius,
      whitePaint,
    );
  }

  @override
  bool shouldRepaint(covariant MessageIconPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dotColor != dotColor;
}
