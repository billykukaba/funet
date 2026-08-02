import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Petit sac FUNET — dépôt puis ouverture.
class AnimatedBag extends StatelessWidget {
  const AnimatedBag({
    super.key,
    required this.drop,
    required this.open,
    required this.visible,
  });

  /// 0 = en main / haut, 1 = au sol.
  final double drop;

  /// 0 = fermé, 1 = ouvert.
  final double open;

  final double visible;

  @override
  Widget build(BuildContext context) {
    if (visible <= 0.01) return const SizedBox.shrink();

    final lift = (1 - drop) * 28;
    final scaleY = 1.0 - 0.08 * Curves.easeOut.transform(drop.clamp(0, 1));
    final flap = open.clamp(0.0, 1.0);

    return Opacity(
      opacity: visible.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, lift),
        child: Transform.scale(
          scaleY: scaleY,
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 44,
            height: 40,
            child: CustomPaint(
              painter: _BagPainter(open: flap),
            ),
          ),
        ),
      ),
    );
  }
}

class _BagPainter extends CustomPainter {
  _BagPainter({required this.open});

  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = FunetColorRoles.surfaceElevated;
    final stroke = Paint()
      ..color = FunetColorRoles.activeIndicator
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final accent = Paint()..color = FunetColorRoles.brandAccentSoft;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 12, size.width - 8, size.height - 14),
      const Radius.circular(8),
    );
    canvas.drawRRect(bodyRect, body);
    canvas.drawRRect(bodyRect, stroke);

    // Anse
    final handle = Path()
      ..moveTo(14, 14)
      ..quadraticBezierTo(size.width / 2, 0, size.width - 14, 14);
    canvas.drawPath(
      handle,
      Paint()
        ..color = FunetColorRoles.iconSecondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    // Volet d’ouverture
    canvas.save();
    canvas.translate(size.width / 2, 12);
    canvas.rotate(-1.15 * open);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: size.width - 10, height: 10),
        const Radius.circular(5),
      ),
      accent,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: size.width - 10, height: 10),
        const Radius.circular(5),
      ),
      stroke,
    );
    canvas.restore();

    // Contenu lumineux quand ouvert
    if (open > 0.05) {
      final glow = Paint()
        ..color = FunetColorRoles.activeIndicator.withOpacity(0.35 * open);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width / 2, 22),
          width: 18 * open,
          height: 10 * open,
        ),
        glow,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BagPainter oldDelegate) =>
      oldDelegate.open != open;
}
