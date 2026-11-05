import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Tokens communs — FUNET Icon System (navigation principale).
///
/// Conteneur ≠ silhouette : [navIconBox] fixe le cadre ;
/// [iconVisualOccupancy] guide l’occupation, pas une grille rigide.
abstract final class FunetIconTokens {
  /// Conteneur logique navigation.
  static const double navIconBox = 28;

  /// Zone de référence d’occupation visuelle (~75 %).
  static const double iconVisualOccupancy = 0.75;

  /// Stroke outline : ratio × box (réf. 0.076 → ~2.1 px @ 28).
  static const double iconStrokeWidthRatio = 0.076;
  static const double iconStrokeWidthMin = 1.6;
  static const double iconStrokeWidthMax = 2.4;

  /// Marge négative minimale relative au box.
  static const double iconNegativeInset = 0.12;

  /// Rayons / arrondis dérivés du box.
  static const double iconCornerRatio = 0.10;

  /// Actif = même taille que inactif (jamais de réduction).
  static const double iconActiveScale = 1.0;

  /// Micro-glow actif — presque imperceptible.
  static const double iconActiveGlowBlur = 5;
  static const double iconActiveGlowOpacity = 0.20;
  static const double iconActiveGlowSpread = 0;

  static Color get iconActiveColor => FunetColors.primary;
  static Color get iconInactiveColor => FunetColorRoles.inactiveIconColor;

  static Color colorFor({required bool active}) =>
      active ? iconActiveColor : iconInactiveColor;
}
