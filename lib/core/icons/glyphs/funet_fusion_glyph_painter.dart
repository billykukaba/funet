import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_painter_base.dart';

/// Fusion — même silhouette ; outline inactif · fill actif.
class FunetFusionGlyphPainter extends FunetIconPainterBase {
  const FunetFusionGlyphPainter({
    required super.state,
    super.colorOverride,
  });

  @override
  Offset get opticalOffset => const Offset(0, 0.02);

  @override
  double get occupancy => 0.80;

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

    void drawPerson({
      required double cx,
      required double headR,
      required double bodyTop,
      required double bodyW,
      required double bodyH,
    }) {
      canvas.drawCircle(
        Offset(o.dx + cx, o.dy + headR + h * 0.04),
        headR,
        paint,
      );
      final left = o.dx + cx - bodyW / 2;
      final top = o.dy + bodyTop;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, bodyW, bodyH),
          topLeft: Radius.circular(bodyW * 0.28),
          topRight: Radius.circular(bodyW * 0.28),
        ),
        paint,
      );
    }

    drawPerson(
      cx: w * 0.22,
      headR: w * 0.10,
      bodyTop: h * 0.46,
      bodyW: w * 0.26,
      bodyH: h * 0.28,
    );
    drawPerson(
      cx: w * 0.78,
      headR: w * 0.10,
      bodyTop: h * 0.46,
      bodyW: w * 0.26,
      bodyH: h * 0.28,
    );
    drawPerson(
      cx: w * 0.50,
      headR: w * 0.125,
      bodyTop: h * 0.40,
      bodyW: w * 0.36,
      bodyH: h * 0.38,
    );
  }
}
