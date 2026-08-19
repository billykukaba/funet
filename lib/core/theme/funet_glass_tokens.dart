import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Tokens glass FUNET — langage visuel commun (Phase 1).
///
/// Les widgets [FunetGlass], [GlassCard], [FunetGlassSurface] et la nav glass
/// doivent s’aligner sur ces valeurs. La refonte complète des surfaces =
/// Phase 3.
abstract final class FunetGlassTokens {
  /// Blur standard (nav, docks, overlays).
  static const double blurStandard = 14;

  /// Blur léger (cartes / couches secondaires).
  static const double blurSoft = 10;

  /// Blur fort (modales / docks immersifs).
  static const double blurStrong = 18;

  /// Remplissage glass sombre (blanc ~6–7 %).
  static const double fillOpacity = 0.065;

  /// Remplissage soft (blanc ~4 %).
  static const double fillOpacitySoft = 0.04;

  /// Remplissage pearl (cartes).
  static Color get fill => FunetColorRoles.neutralSurface;

  static Color get fillStrong => FunetColorRoles.neutralSurfaceStrong;

  static Color get border => FunetColorRoles.neutralBorder;

  static Color get borderSubtle => FunetColorRoles.neutralBorderSubtle;

  /// Highlight haut de glass (luminosité discrète).
  static Color get highlight => const Color(0x14FFFFFF);

  static double get radiusCard => FunetRadius.card;

  static double get radiusNav => 26;

  static BorderRadius get cardBorderRadius => FunetRadius.cardBorder;

  static BoxDecoration decoration({
    double radius = FunetRadius.card,
    double fillOpacity = fillOpacity,
    bool bordered = true,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: Colors.white.withOpacity(fillOpacity),
      border: bordered
          ? Border.all(color: border, width: 1)
          : null,
    );
  }
}
