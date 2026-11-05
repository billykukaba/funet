import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_painter_base.dart';

/// Accueil — même path ; outline inactif · fill actif.
class FunetHomeGlyphPainter extends FunetIconPainterBase {
  const FunetHomeGlyphPainter({
    required super.state,
    super.colorOverride,
  });

  @override
  Offset get opticalOffset => const Offset(0, 0.01);

  @override
  double get occupancy => 0.78;

  @override
  void paintGlyph(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    required bool filled,
    required Paint stroke,
  }) {
    final w = rect.width;
    final h = rect.height;
    final o = rect.topLeft;

    final roofTopY = o.dy + h * 0.08;
    final roofShoulderY = o.dy + h * 0.40;
    final leftWall = o.dx + w * 0.18;
    final rightWall = o.dx + w * 0.82;
    final leftRoof = o.dx + w * 0.06;
    final rightRoof = o.dx + w * 0.94;
    final wallBottom = o.dy + h * 0.92;
    final wallRadius = w * 0.08;

    final doorLeft = o.dx + w * 0.42;
    final doorRight = o.dx + w * 0.58;
    final doorTop = o.dy + h * 0.62;
    final doorArch = o.dy + h * 0.58;

    final path = Path()
      ..moveTo(o.dx + w * 0.50, roofTopY)
      ..lineTo(rightRoof, roofShoulderY)
      ..lineTo(rightWall, roofShoulderY)
      ..lineTo(rightWall, wallBottom - wallRadius)
      ..quadraticBezierTo(
        rightWall,
        wallBottom,
        rightWall - wallRadius,
        wallBottom,
      )
      ..lineTo(doorRight, wallBottom)
      ..lineTo(doorRight, doorTop)
      ..quadraticBezierTo(doorRight, doorArch, o.dx + w * 0.50, doorArch)
      ..quadraticBezierTo(doorLeft, doorArch, doorLeft, doorTop)
      ..lineTo(doorLeft, wallBottom)
      ..lineTo(leftWall + wallRadius, wallBottom)
      ..quadraticBezierTo(leftWall, wallBottom, leftWall, wallBottom - wallRadius)
      ..lineTo(leftWall, roofShoulderY)
      ..lineTo(leftRoof, roofShoulderY)
      ..close();

    canvas.drawPath(path, paint);
  }
}
