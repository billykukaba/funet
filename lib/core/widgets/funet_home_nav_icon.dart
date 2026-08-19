import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Icône Home nav FUNET — maison outline (toit, cheminée, porte arrondie).
///
/// Design de référence [HomeOutlinePainter] : trait arrondi, proportions
/// stables à toute taille de nav.
class FunetHomeNavIcon extends StatelessWidget {
  const FunetHomeNavIcon({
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
        painter: HomeOutlinePainter(color: resolved),
      ),
    );
  }
}

/// Maison outline — trait unique (murs, toit, cheminée, porte).
class HomeOutlinePainter extends CustomPainter {
  HomeOutlinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Point de départ : bas gauche de la maison
    path.moveTo(w * 0.20, h * 0.85);

    // Mur gauche
    path.lineTo(w * 0.20, h * 0.50);

    // Débordement gauche du toit
    path.lineTo(w * 0.12, h * 0.50);

    // Pente gauche du toit
    path.lineTo(w * 0.50, h * 0.15);

    // Pente droite du toit (arrêt au niveau de la cheminée)
    path.lineTo(w * 0.72, h * 0.35);

    // Cheminée (montée, sommet, descente)
    path.lineTo(w * 0.72, h * 0.15);
    path.lineTo(w * 0.82, h * 0.15);
    path.lineTo(w * 0.82, h * 0.44);

    // Fin de la pente droite du toit
    path.lineTo(w * 0.88, h * 0.50);

    // Débordement droit du toit
    path.lineTo(w * 0.80, h * 0.50);

    // Mur droit
    path.lineTo(w * 0.80, h * 0.85);

    // Base droite
    path.lineTo(w * 0.62, h * 0.85);

    // Porte (montée, haut arrondi, descente)
    path.lineTo(w * 0.62, h * 0.62);
    path.quadraticBezierTo(w * 0.62, h * 0.55, w * 0.57, h * 0.55);
    path.lineTo(w * 0.43, h * 0.55);
    path.quadraticBezierTo(w * 0.38, h * 0.55, w * 0.38, h * 0.62);
    path.lineTo(w * 0.38, h * 0.85);

    // Fermeture du tracé à la base gauche
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant HomeOutlinePainter oldDelegate) =>
      oldDelegate.color != color;
}
