import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Stylized Jarvis face / logo for FUNET Home.
class JarvisFaceAvatar extends StatelessWidget {
  const JarvisFaceAvatar({
    super.key,
    this.size = 56,
    this.active = false,
    this.showLabels = true,
  });

  final double size;
  final bool active;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: active
              ? [
                  FunetColors.goldSoft,
                  FunetColors.gold,
                  const Color(0xFF8B6914)
                ]
              : [
                  const Color(0xFF1A1A1F),
                  const Color(0xFF0E0E12),
                  Colors.black
                ],
        ),
        border: Border.all(
          color: active ? FunetColors.gold : FunetColors.gold.withOpacity(0.45),
          width: active ? 2.4 : 1.4,
        ),
        boxShadow: active
            ? [
                const BoxShadow(
                  color: FunetColors.goldGlow,
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _JarvisFacePainter(active: active),
      ),
    );

    if (!showLabels) return face;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        face,
        const SizedBox(height: 6),
        Text(
          'IA',
          style: TextStyle(
            color: FunetColors.gold.withOpacity(0.9),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'JARVIS',
          style: TextStyle(
            color: active ? FunetColors.goldSoft : Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}

class _JarvisFacePainter extends CustomPainter {
  _JarvisFacePainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final eyePaint = Paint()
      ..color = active ? Colors.white : FunetColors.goldSoft.withOpacity(0.85);
    final arcPaint = Paint()
      ..color = active ? Colors.white70 : FunetColors.gold.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawCircle(center + Offset(-size.width * 0.14, -size.height * 0.04),
        size.width * 0.055, eyePaint);
    canvas.drawCircle(center + Offset(size.width * 0.14, -size.height * 0.04),
        size.width * 0.055, eyePaint);

    final smile = Path();
    smile.addArc(
      Rect.fromCenter(
        center: center + Offset(0, size.height * 0.08),
        width: size.width * 0.34,
        height: size.height * 0.18,
      ),
      0.1,
      3.0,
    );
    canvas.drawPath(smile, arcPaint);

    final letter = TextPainter(
      text: TextSpan(
        text: 'J',
        style: TextStyle(
          color: FunetColors.gold.withOpacity(0.25),
          fontSize: size.width * 0.42,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    letter.paint(
      canvas,
      center - Offset(letter.width / 2, letter.height * 0.62),
    );
  }

  @override
  bool shouldRepaint(covariant _JarvisFacePainter oldDelegate) =>
      oldDelegate.active != active;
}
