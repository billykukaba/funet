import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Avion en papier vectoriel FUNET — forme seule, sans traînée ni photo.
///
/// Perspective ¾, nez vers le haut-droite (~45°), traits nets et élégants.
class FunetPaperPlanePainter extends CustomPainter {
  const FunetPaperPlanePainter({
    required this.color,
    this.strokeWidth = 2.4,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final fill = Paint()
      ..color = color.withOpacity(0.06)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Coordonnées normalisées 0–1 (repère local de l’icône).
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);

    // Nez (haut-droite) → queue (bas-gauche).
    final nose = p(0.92, 0.10);
    final leftWingTip = p(0.10, 0.38);
    final rightWingTip = p(0.48, 0.88);
    final keel = p(0.38, 0.62);
    final fold = p(0.55, 0.42);

    final body = Path()
      ..moveTo(nose.dx, nose.dy)
      ..lineTo(leftWingTip.dx, leftWingTip.dy)
      ..lineTo(fold.dx, fold.dy)
      ..close();

    final rightWing = Path()
      ..moveTo(nose.dx, nose.dy)
      ..lineTo(fold.dx, fold.dy)
      ..lineTo(rightWingTip.dx, rightWingTip.dy)
      ..close();

    final underFold = Path()
      ..moveTo(fold.dx, fold.dy)
      ..lineTo(keel.dx, keel.dy)
      ..lineTo(rightWingTip.dx, rightWingTip.dy)
      ..close();

    canvas.drawPath(body, fill);
    canvas.drawPath(rightWing, fill);
    canvas.drawPath(underFold, fill);

    canvas.drawPath(body, stroke);
    canvas.drawPath(rightWing, stroke);
    canvas.drawPath(underFold, stroke);

    // Plis intérieurs (lecture 3D).
    canvas.drawLine(nose, fold, stroke);
    canvas.drawLine(fold, keel, stroke..strokeWidth = strokeWidth * 0.85);
  }

  @override
  bool shouldRepaint(covariant FunetPaperPlanePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Widget avion papier prêt à animer.
class FunetPaperPlaneIcon extends StatelessWidget {
  const FunetPaperPlaneIcon({
    super.key,
    this.size = 28,
    this.color = const Color(0xFF121212),
    this.strokeWidth,
  });

  final double size;
  final Color color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: FunetPaperPlanePainter(
        color: color,
        strokeWidth: strokeWidth ?? (size * 0.085).clamp(1.8, 2.8),
      ),
    );
  }
}

/// Traînée lumineuse très discrète derrière l’avion.
class FunetPaperPlaneTrailPainter extends CustomPainter {
  const FunetPaperPlaneTrailPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.05 || progress >= 0.95) return;
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.15, size.height * 0.85),
        Offset(size.width * 0.55, size.height * 0.45),
        [
          color.withOpacity(0),
          color.withOpacity(0.18 * (1 - progress)),
          color.withOpacity(0),
        ],
        const [0.0, 0.55, 1.0],
      )
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.72,
        size.width * 0.42,
        size.height * 0.55,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FunetPaperPlaneTrailPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
