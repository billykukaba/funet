import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// ===============================================================
/// FUNET — POUR TOI / FOR YOU NAVIGATION ICON
/// ===============================================================
///
/// Icône personnalisée pour la section « Pour toi » de Flow.
///
/// Composition :
/// - étoile pleine en partie supérieure ;
/// - main stylisée orientée vers la droite ;
/// - silhouette compacte ;
/// - proportions contrôlées ;
/// - aucun fond.
///
/// États :
/// - inactif : blanc FUNET
/// - actif   : bleu FUNET
///
/// La géométrie reste strictement identique.
/// Seule la couleur change.
/// ===============================================================
class FunetForYouNavIcon extends StatelessWidget {
  const FunetForYouNavIcon({
    super.key,
    this.active = false,
    this.size = 28.0,
  });

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FunetForYouIconPainter(
          color: active ? FunetColors.primary : FunetColors.textPrimary,
        ),
      ),
    );
  }
}

class _FunetForYouIconPainter extends CustomPainter {
  const _FunetForYouIconPainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // =============================================================
    // ÉTOILE
    // =============================================================

    final starCenter = Offset(
      w * 0.50,
      h * 0.18,
    );

    final outerRadius = w * 0.145;
    final innerRadius = w * 0.060;

    final star = Path();

    for (var i = 0; i < 10; i++) {
      final angle = -90.0 + (i * 36.0);
      final radians = angle * math.pi / 180.0;

      final radius = i.isEven ? outerRadius : innerRadius;

      final point = Offset(
        starCenter.dx + radius * math.cos(radians),
        starCenter.dy + radius * math.sin(radians),
      );

      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }

    star.close();

    canvas.drawPath(star, paint);

    // =============================================================
    // MAIN — SILHOUETTE PRINCIPALE
    // =============================================================

    final hand = Path();

    // Poignet / extrémité gauche.
    hand.moveTo(
      w * 0.08,
      h * 0.68,
    );

    hand.lineTo(
      w * 0.27,
      h * 0.91,
    );

    // Partie inférieure de la paume.
    hand.lineTo(
      w * 0.39,
      h * 0.80,
    );

    hand.lineTo(
      w * 0.68,
      h * 0.80,
    );

    // Partie supérieure de la paume.
    hand.quadraticBezierTo(
      w * 0.76,
      h * 0.79,
      w * 0.82,
      h * 0.73,
    );

    hand.quadraticBezierTo(
      w * 0.88,
      h * 0.67,
      w * 0.85,
      h * 0.61,
    );

    hand.quadraticBezierTo(
      w * 0.83,
      h * 0.56,
      w * 0.78,
      h * 0.57,
    );

    // Doigt droit.
    hand.lineTo(
      w * 0.62,
      h * 0.67,
    );

    // Doigt relevé / index.
    hand.lineTo(
      w * 0.69,
      h * 0.58,
    );

    hand.quadraticBezierTo(
      w * 0.73,
      h * 0.53,
      w * 0.69,
      h * 0.49,
    );

    hand.quadraticBezierTo(
      w * 0.65,
      h * 0.45,
      w * 0.61,
      h * 0.49,
    );

    // Descente vers la paume.
    hand.lineTo(
      w * 0.49,
      h * 0.63,
    );

    // Pouce.
    hand.quadraticBezierTo(
      w * 0.43,
      h * 0.57,
      w * 0.37,
      h * 0.59,
    );

    hand.lineTo(
      w * 0.21,
      h * 0.69,
    );

    hand.close();

    canvas.drawPath(hand, paint);

    // =============================================================
    // DÉTAIL INTÉRIEUR DE LA MAIN
    // =============================================================

    final detailPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final detail = Path();

    detail.moveTo(
      w * 0.43,
      h * 0.67,
    );

    detail.quadraticBezierTo(
      w * 0.53,
      h * 0.72,
      w * 0.64,
      h * 0.69,
    );

    canvas.drawPath(
      detail,
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant _FunetForYouIconPainter oldDelegate,
  ) {
    return oldDelegate.color != color;
  }
}
