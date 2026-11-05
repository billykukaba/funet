import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_painter_base.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Flow — même silhouette ; actif = cadre plein + play découpé lisible.
class FunetFlowGlyphPainter extends FunetIconPainterBase {
  const FunetFlowGlyphPainter({
    required super.state,
    super.colorOverride,
  });

  @override
  Offset get opticalOffset => const Offset(-0.01, 0.02);

  @override
  double get occupancy => 0.76;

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
    final radius = FunetIconTokens.iconCornerRatio * w * 0.95;

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        o.dx + w * 0.10,
        o.dy + h * 0.18,
        w * 0.80,
        h * 0.68,
      ),
      Radius.circular(radius),
    );

    final play = Path()
      ..moveTo(o.dx + w * 0.40, o.dy + h * 0.36)
      ..lineTo(o.dx + w * 0.40, o.dy + h * 0.68)
      ..lineTo(o.dx + w * 0.66, o.dy + h * 0.52)
      ..close();

    canvas.drawLine(
      Offset(o.dx + w * 0.22, o.dy + h * 0.08),
      Offset(o.dx + w * 0.78, o.dy + h * 0.08),
      stroke,
    );

    if (filled) {
      canvas.drawRRect(body, paint);
      // Play lisible sur le fill (découpe visuelle claire).
      canvas.drawPath(
        play,
        Paint()
          ..color = FunetColorRoles.backgroundPrimary
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
    } else {
      canvas.drawRRect(body, paint);
      canvas.drawPath(play, paint);
    }
  }
}
