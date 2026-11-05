import 'package:flutter/material.dart';

/// Dessin unique des réactions de publication.
///
/// Grille 24×24, zone de tracé ~20×20, trait 1,75 px, caps arrondis.
/// Le cercle Flow n’est pas dessiné ici : il reste au conteneur parent.
abstract final class FunetReactionGlyphGeometry {
  static const double canvas = 24;
  static const double stroke = 1.75;

  static void drawLike(
    Canvas canvas,
    Size size, {
    required Color color,
    required bool filled,
    double strokeWidth = stroke,
  }) {
    _withGrid(canvas, size, () {
      final path = _heart();
      final paint = Paint()
        ..color = color
        ..isAntiAlias = true
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (filled) {
        final highlight = Color.lerp(color, const Color(0xFFFFFFFF), 0.34)!;
        paint
          ..style = PaintingStyle.fill
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [highlight, color],
          ).createShader(const Rect.fromLTWH(3.2, 3.2, 17.6, 17.4));
      } else {
        paint.style = PaintingStyle.stroke;
      }
      canvas.drawPath(path, paint);
    });
  }

  static void drawComment(
    Canvas canvas,
    Size size, {
    required Color color,
    required bool filled,
    double strokeWidth = stroke,
  }) {
    _withGrid(canvas, size, () {
      final bubble = _commentBubble();
      final paint = Paint()
        ..color = color
        ..isAntiAlias = true
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(bubble, paint);
    });
  }

  static void drawShare(
    Canvas canvas,
    Size size, {
    required Color color,
    double strokeWidth = stroke,
  }) {
    _withGrid(canvas, size, () {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      canvas.drawPath(_shareArrow(), paint);
    });
  }

  static void drawBookmark(
    Canvas canvas,
    Size size, {
    required Color color,
    required bool filled,
    double strokeWidth = stroke,
  }) {
    _withGrid(canvas, size, () {
      final paint = Paint()
        ..color = color
        ..isAntiAlias = true
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(_bookmark(), paint);
    });
  }

  static void drawMore(
    Canvas canvas,
    Size size, {
    required Color color,
  }) {
    _withGrid(canvas, size, () {
      final fill = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      // Trois points horizontaux, visibles, espacement régulier.
      const radius = 1.65;
      const y = 12.0;
      canvas.drawCircle(const Offset(5.6, y), radius, fill);
      canvas.drawCircle(const Offset(12, y), radius, fill);
      canvas.drawCircle(const Offset(18.4, y), radius, fill);
    });
  }

  static void _withGrid(Canvas target, Size size, VoidCallback draw) {
    if (size.width <= 0 || size.height <= 0) return;
    final scale = size.shortestSide / canvas;
    target.save();
    target.translate(
      (size.width - canvas * scale) / 2,
      (size.height - canvas * scale) / 2,
    );
    target.scale(scale);
    draw();
    target.restore();
  }

  /// Cœur reconnaissable, contour net, intérieur vide au repos.
  static Path _heart() {
    return Path()
      ..moveTo(12, 19.8)
      ..cubicTo(7.4, 16.4, 4.2, 13.5, 4.2, 9.7)
      ..cubicTo(4.2, 6.8, 6.3, 4.6, 8.8, 4.6)
      ..cubicTo(10.3, 4.6, 11.4, 5.4, 12, 6.6)
      ..cubicTo(12.6, 5.4, 13.7, 4.6, 15.2, 4.6)
      ..cubicTo(17.7, 4.6, 19.8, 6.8, 19.8, 9.7)
      ..cubicTo(19.8, 13.5, 16.6, 16.4, 12, 19.8)
      ..close();
  }

  /// Bulle arrondie vide, petite queue en bas. Pas de points dedans.
  static Path _commentBubble() {
    const left = 3.6;
    const top = 3.4;
    const right = 20.4;
    const bottom = 16.2;
    const radius = 6.2;
    return Path()
      ..moveTo(left + radius, top)
      ..lineTo(right - radius, top)
      ..quadraticBezierTo(right, top, right, top + radius)
      ..lineTo(right, bottom - radius)
      ..quadraticBezierTo(right, bottom, right - radius, bottom)
      ..lineTo(13.1, bottom)
      ..lineTo(8.7, 20.5)
      ..lineTo(9.2, bottom)
      ..lineTo(left + radius, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - radius)
      ..lineTo(left, top + radius)
      ..quadraticBezierTo(left, top, left + radius, top)
      ..close();
  }

  /// Flèche vers le haut à droite : tête nette, tige courbe.
  static Path _shareArrow() {
    return Path()
      ..moveTo(6.4, 16.4)
      ..cubicTo(6.6, 10.6, 11.2, 8.2, 16.2, 7.6)
      ..moveTo(12.2, 4.4)
      ..lineTo(18.6, 5.2)
      ..lineTo(16.4, 11.6);
  }

  /// Ruban, coins hauts adoucis, encoche en V.
  static Path _bookmark() {
    return Path()
      ..moveTo(7.2, 3.45)
      ..lineTo(16.8, 3.45)
      ..quadraticBezierTo(18.55, 3.45, 18.55, 5.2)
      ..lineTo(18.55, 20.55)
      ..lineTo(12, 16.05)
      ..lineTo(5.45, 20.55)
      ..lineTo(5.45, 5.2)
      ..quadraticBezierTo(5.45, 3.45, 7.2, 3.45)
      ..close();
  }
}
