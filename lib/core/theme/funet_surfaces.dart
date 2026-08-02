import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';

/// Opacités standardisées FUNET — transparence contrôlée, jamais aveuglante.
abstract final class FunetOpacity {
  static const double ghost = 0.04;
  static const double soft = 0.08;
  static const double medium = 0.14;
  static const double strong = 0.22;
  static const double overlay = 0.45;
  static const double scrim = 0.55;
  static const double disabled = 0.45;
  static const double mutedText = 0.62;
}

/// Surfaces premium réutilisables — profondeur légère, lisibilité prioritaire.
abstract final class FunetSurfaces {
  static Color get canvas => FunetColorRoles.backgroundPrimary;

  static Color get panel => FunetColorRoles.surfacePrimary;

  static Color get elevated => FunetColorRoles.surfaceElevated;

  /// Surface flottante translucide (listes, chips, nav).
  static Color get translucent => FunetColorRoles.neutralSurface;

  static Color get translucentStrong => FunetColorRoles.neutralSurfaceStrong;

  static Color get hairline => FunetColorRoles.neutralBorderSubtle;

  static Color get hairlineStrong => FunetColorRoles.neutralBorder;

  /// Bleu secondaire doux (accents non primaires).
  static Color get accentSoft => FunetColors.funetBlueSoft;

  /// Verre perle — jamais blanc pur (#FFFFFF).
  /// Gris perle translucide pour laisser voir le fond personnalisé.
  static const Color pearlGlass = Color(0x26F0F2F5);

  /// Bordure perle discrète.
  static const Color pearlBorder = Color(0x30E4E8ED);

  /// Fill perle un peu plus présent (cartes compactes).
  static const Color pearlFill = Color(0x2CEEF1F4);

  static BoxDecoration panelDecoration({
    BorderRadius? radius,
    bool elevated = false,
    bool bordered = true,
  }) {
    return BoxDecoration(
      color: elevated ? FunetSurfaces.elevated : FunetSurfaces.translucent,
      borderRadius: radius ?? FunetRadius.cardBorder,
      border: bordered
          ? Border.all(color: FunetSurfaces.hairline, width: 1)
          : null,
      boxShadow: elevated ? FunetShadows.card : FunetShadows.low,
    );
  }

  static BoxDecoration floatingDecoration({BorderRadius? radius}) {
    return BoxDecoration(
      color: FunetSurfaces.translucentStrong,
      borderRadius: radius ?? BorderRadius.circular(FunetRadius.l),
      border: Border.all(color: FunetSurfaces.hairlineStrong, width: 1),
      boxShadow: FunetShadows.floating,
    );
  }

  /// Séparateur premium — visible, raffiné, dégradé latéral.
  static BoxDecoration hairlineGradient({
    Color? accent,
  }) {
    final mid = accent ?? FunetColors.funetBlue.withOpacity(0.35);
    return BoxDecoration(
      borderRadius: BorderRadius.circular(1),
      gradient: LinearGradient(
        colors: [
          Colors.transparent,
          mid,
          Colors.white.withOpacity(0.38),
          mid,
          Colors.transparent,
        ],
        stops: const [0, 0.18, 0.5, 0.82, 1],
      ),
    );
  }
}
