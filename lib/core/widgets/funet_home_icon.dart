import 'package:flutter/material.dart';

/// Icône Home FUNET — maison pleine (toit + cheminée + porte).
class FunetHomeIcon extends StatelessWidget {
  const FunetHomeIcon({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Home',
      child: CustomPaint(
        size: Size.square(size),
        painter: FunetHomeFilledPainter(color: color),
      ),
    );
  }
}

class FunetHomeFilledPainter extends CustomPainter {
  const FunetHomeFilledPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Toit — pointe supérieure
    path.moveTo(w * 0.5, h * 0.25);

    // Pente droite vers la cheminée
    path.lineTo(w * 0.72, h * 0.38);

    // Cheminée
    path.lineTo(w * 0.72, h * 0.23);
    path.lineTo(w * 0.82, h * 0.23);
    path.lineTo(w * 0.82, h * 0.44);

    // Fin pente droite
    path.lineTo(w * 0.90, h * 0.49);

    // Mur droit (coin inférieur arrondi)
    path.lineTo(w * 0.85, h * 0.80);
    path.quadraticBezierTo(w * 0.85, h * 0.85, w * 0.78, h * 0.85);

    // Bas droit → porte
    path.lineTo(w * 0.62, h * 0.85);

    // Porte (entrée arrondie)
    path.lineTo(w * 0.62, h * 0.58);
    path.quadraticBezierTo(w * 0.62, h * 0.54, w * 0.58, h * 0.54);
    path.lineTo(w * 0.42, h * 0.54);
    path.quadraticBezierTo(w * 0.38, h * 0.54, w * 0.38, h * 0.58);
    path.lineTo(w * 0.38, h * 0.85);

    // Bas gauche
    path.lineTo(w * 0.22, h * 0.85);
    path.quadraticBezierTo(w * 0.15, h * 0.85, w * 0.15, h * 0.80);

    // Mur gauche → toit
    path.lineTo(w * 0.10, h * 0.49);
    path.lineTo(w * 0.5, h * 0.25);

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FunetHomeFilledPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
