import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_geometry.dart';
import 'package:funet/core/icons/funet_icon_state.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';

/// Base commune des painters FUNET.
///
/// Même silhouette actif / inactif.
/// Inactif → outline · Actif → fill FUNET Blue (si [fillWhenActive]).
abstract class FunetIconPainterBase extends CustomPainter {
  const FunetIconPainterBase({
    required this.state,
    this.colorOverride,
  });

  final FunetIconState state;
  final Color? colorOverride;

  /// Décalage optique relatif au box (−0.5…0.5).
  Offset get opticalOffset => Offset.zero;

  /// Occupation locale (défaut = token famille).
  double get occupancy => FunetIconTokens.iconVisualOccupancy;

  /// Remplissage FUNET Blue à l’état actif (même path).
  bool get fillWhenActive => true;

  Color get color =>
      colorOverride ?? FunetIconTokens.colorFor(active: state.isActive);

  bool get isFilled => state.isActive && fillWhenActive;

  Paint strokePaint(double box) {
    return Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = FunetIconGeometry.strokeFor(box)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
  }

  Paint fillPaint() {
    return Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
  }

  Rect glyphRect(Size size) => FunetIconGeometry.contentRect(
        size,
        opticalOffset: opticalOffset,
        occupancy: occupancy,
      );

  /// Dessine le glyphe. [filled] = état actif avec fill.
  void paintGlyph(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    required bool filled,
    required Paint stroke,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final box = size.shortestSide;
    final rect = glyphRect(size);
    final stroke = strokePaint(box);
    final filled = isFilled;
    final paint = filled ? fillPaint() : stroke;
    paintGlyph(canvas, rect, paint, filled: filled, stroke: stroke);
  }

  @override
  bool shouldRepaint(covariant FunetIconPainterBase oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.colorOverride != colorOverride;
  }
}
