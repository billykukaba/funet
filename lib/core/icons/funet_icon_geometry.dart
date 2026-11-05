import 'dart:ui';

import 'package:funet/core/icons/funet_icon_tokens.dart';

/// Règles géométriques partagées — occupation, stroke, inset, optique.
abstract final class FunetIconGeometry {
  /// Stroke cohérent pour toute la famille outline.
  static double strokeFor(double box) {
    return (box * FunetIconTokens.iconStrokeWidthRatio).clamp(
      FunetIconTokens.iconStrokeWidthMin,
      FunetIconTokens.iconStrokeWidthMax,
    );
  }

  /// Inset négatif (respiration dans le conteneur).
  static double insetFor(double box) =>
      box * FunetIconTokens.iconNegativeInset;

  /// Rectangle de dessin centré, occupancy + offset optique.
  static Rect contentRect(
    Size box, {
    Offset opticalOffset = Offset.zero,
    double occupancy = FunetIconTokens.iconVisualOccupancy,
  }) {
    final side = box.shortestSide * occupancy;
    final left = (box.width - side) / 2 + opticalOffset.dx * box.width;
    final top = (box.height - side) / 2 + opticalOffset.dy * box.height;
    return Rect.fromLTWH(left, top, side, side);
  }

  static double cornerRadiusFor(double box) =>
      box * FunetIconTokens.iconCornerRatio;
}
