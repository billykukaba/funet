import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Bulle de discussion discrète — forme Messenger, couleurs thème FUNET.
class LoginIntroBubble extends StatelessWidget {
  const LoginIntroBubble({
    super.key,
    required this.text,
    this.alignEnd = false,
    this.opacity = 1,
  });

  final String text;
  final bool alignEnd;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.01) return const SizedBox.shrink();

    final bubble = Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: CustomPaint(
        painter: _BubblePainter(
          color: FunetColorRoles.surfaceElevated,
          borderColor: FunetColorRoles.neutralBorder,
          tailOnRight: alignEnd,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 200),
          padding: EdgeInsets.fromLTRB(
            alignEnd ? 12 : 16,
            10,
            alignEnd ? 16 : 12,
            10,
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: FunetColorRoles.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ),
      ),
    );

    return Align(
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: bubble,
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({
    required this.color,
    required this.borderColor,
    required this.tailOnRight,
  });

  final Color color;
  final Color borderColor;
  final bool tailOnRight;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(tailOnRight ? 0 : 6, 0, size.width - 6, size.height),
      const Radius.circular(16),
    );

    final path = Path()..addRRect(r);
    final tipX = tailOnRight ? size.width : 0.0;
    final baseX = tailOnRight ? size.width - 10 : 10.0;
    final tipY = size.height - 10;
    path.moveTo(baseX, tipY);
    path.lineTo(tipX, size.height);
    path.lineTo(baseX, tipY + 8);
    path.close();

    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.tailOnRight != tailOnRight;
  }
}
