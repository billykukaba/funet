import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_painter_base.dart';

/// Découvrir — même silhouette ; tuiles pleines à l’actif, loupe en stroke.
class FunetDiscoverGlyphPainter extends FunetIconPainterBase {
  const FunetDiscoverGlyphPainter({
    required super.state,
    super.colorOverride,
  });

  @override
  Offset get opticalOffset => const Offset(-0.01, -0.01);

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

    final tile = w * 0.34;
    final gap = w * 0.10;
    final radius = w * 0.06;
    final leftX = o.dx + w * 0.06;
    final topY = o.dy + h * 0.06;
    final rightX = leftX + tile + gap;
    final bottomY = topY + tile + gap;

    for (final origin in [
      Offset(leftX, topY),
      Offset(rightX, topY),
      Offset(leftX, bottomY),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(origin.dx, origin.dy, tile, tile),
          Radius.circular(radius),
        ),
        paint,
      );
    }

    final cx = rightX + tile * 0.52;
    final cy = bottomY + tile * 0.48;
    final r = tile * 0.38;

    // Loupe toujours en stroke pour rester lisible (plein ou contour).
    canvas.drawCircle(Offset(cx, cy), r, stroke);
    canvas.drawLine(
      Offset(cx + r * 0.62, cy + r * 0.62),
      Offset(cx + r * 1.28, cy + r * 1.28),
      stroke,
    );
  }
}
