import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Famille des glyphes de réactions FUNET.
enum FunetReactionGlyphKind {
  like,
  comment,
  share,
  bookmark,
  more,
}

/// Tokens des glyphes de réactions FUNET (Phase D2).
///
/// Grille de design 48×48 — même famille que la navigation.
abstract final class FunetReactionGlyphTokens {
  static const double designSize = 48.0;

  /// Taille d’affichage cible (icône seule, grille 24).
  static const double displaySize = 24.0;

  /// Trait outline sur la grille 24.
  static const double strokeWidthPx = 1.75;

  /// Cercle Flow cible — le pictogramme ne dessine pas ce cercle.
  static const double flowCircleDiameter = 46.0;

  /// Icône 24 px dans un cercle de 46 px.
  static double iconSizeInCircle(double circle) =>
      circle * (displaySize / flowCircleDiameter);

  /// Compteur cible.
  static const double counterFontSize = 13.0;

  /// Espacement vertical rail.
  static const double verticalGap = 16.0;

  /// Stroke outline ramené à la grille 48 (équivalent 1,75 px @ 24).
  static const double strokeWidthDesign = 3.5;

  /// Occupation visuelle dans le box.
  static const double occupancy = 0.78;

  /// Like actif — rouge sémantique existant.
  static Color get likeActive => FunetColorRoles.likeActive;

  /// Icône inactive selon luminosité du thème.
  static Color inactiveColor(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    if (brightness == Brightness.light) {
      return FunetColorRoles.lightTextPrimary;
    }
    return FunetColorRoles.reactionIcon;
  }

  /// Actif non-like (contour accent discret).
  static Color activeNeutral(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    if (brightness == Brightness.light) {
      return FunetColors.primary;
    }
    return FunetColors.primary;
  }

  static double strokeFor(double box) {
    final s = box * (strokeWidthDesign / designSize);
    return s.clamp(1.5, 2.4);
  }
}
