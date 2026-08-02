import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Avatar stylisé FUNET — marche / dépôt / geste (pas une copie du modèle).
class AnimatedAvatar extends StatelessWidget {
  const AnimatedAvatar({
    super.key,
    required this.walk,
    required this.stepBack,
    required this.snap,
    required this.exit,
  });

  /// 0 = hors écran gauche, 1 = centre.
  final double walk;

  /// 0 = au centre, 1 = légèrement en arrière (vers la gauche).
  final double stepBack;

  /// 0→1 geste du doigt.
  final double snap;

  /// 0→1 disparition après révélation du formulaire.
  final double exit;

  @override
  Widget build(BuildContext context) {
    final opacity = (1.0 - exit).clamp(0.0, 1.0);
    if (opacity <= 0.01) return const SizedBox.shrink();

    final bob = math.sin(walk * math.pi * 6) * 3.0 * (1 - stepBack);
    final legSwing = math.sin(walk * math.pi * 6) * 0.22 * (1 - stepBack);
    final armSwing = -legSwing;
    final snapLift = Curves.easeOut.transform(snap.clamp(0.0, 1.0));
    final fingerAngle = -0.55 * snapLift + 0.15 * math.sin(snap * math.pi * 2);

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, bob - 4 * stepBack),
        child: SizedBox(
          width: 56,
          height: 88,
          child: CustomPaint(
            painter: _AvatarPainter(
              legSwing: legSwing,
              armSwing: armSwing,
              fingerAngle: fingerAngle,
              snapLift: snapLift,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter({
    required this.legSwing,
    required this.armSwing,
    required this.fingerAngle,
    required this.snapLift,
  });

  final double legSwing;
  final double armSwing;
  final double fingerAngle;
  final double snapLift;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = FunetColorRoles.textPrimary;
    final accent = Paint()..color = FunetColorRoles.activeIndicator;
    final soft = Paint()..color = FunetColorRoles.iconSecondary;

    final cx = size.width / 2;

    // Tête
    canvas.drawCircle(Offset(cx, 12), 10, fill);
    canvas.drawCircle(
        Offset(cx, 12),
        10.5,
        Paint()
          ..color = FunetColorRoles.brandAccentSoft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    // Corps
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, 38), width: 18, height: 28),
      const Radius.circular(8),
    );
    canvas.drawRRect(body, soft);

    // Bras
    _limb(canvas, Offset(cx - 8, 30), armSwing - 0.15, soft, left: true);
    _limb(
      canvas,
      Offset(cx + 8, 28 - 6 * snapLift),
      fingerAngle + 0.1,
      accent,
      left: false,
      length: 18 + 4 * snapLift,
    );

    // Jambes
    _limb(canvas, Offset(cx - 4, 50), legSwing, fill, left: true, length: 22);
    _limb(canvas, Offset(cx + 4, 50), -legSwing, fill, left: false, length: 22);
  }

  void _limb(
    Canvas canvas,
    Offset origin,
    double angle,
    Paint paint, {
    required bool left,
    double length = 16,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left ? -3 : -1, 0, 4, length),
        const Radius.circular(2),
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter oldDelegate) {
    return oldDelegate.legSwing != legSwing ||
        oldDelegate.armSwing != armSwing ||
        oldDelegate.fingerAngle != fingerAngle ||
        oldDelegate.snapLift != snapLift;
  }
}
