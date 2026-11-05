import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_palette.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Signature visuelle HOME — LUXURY finish :
/// DEPTH · GLASS · GLOW · MOTION · FOCUS · MOMENT.
///
/// Couche de finition — pas un nouveau thème.
/// Luxe = maîtrise + espace + matières + lumière rare.
abstract final class HomeFunetSignature {
  static bool get _dark => FunetAppearance.instance.isDark;

  /// Light Luxury : ombres ivoire-douces. Midnight : profondeur déjà construite.
  static double get _depthWeight => _dark ? 1.0 : 0.46;

  static Color _depthColor(double opacity) {
    return Colors.black.withOpacity((opacity * _depthWeight).clamp(0.0, 1.0));
  }

  // —— DEPTH (ombres douces & larges — jamais agressives) ——

  /// Niveau 3 — sections / rails.
  static List<BoxShadow> depthSection({double strength = 1}) {
    final t = strength.clamp(0.6, 1.05);
    return [
      BoxShadow(
        color: _depthColor(0.16 * t),
        blurRadius: 12,
        offset: const Offset(0, 4),
        spreadRadius: -3,
      ),
    ];
  }

  /// Niveau 4 — publication / média (galeries premium).
  static List<BoxShadow> depthPublication({double strength = 1}) {
    final t = strength.clamp(0.5, 1.15);
    return [
      BoxShadow(
        color: _depthColor(0.20 * t),
        blurRadius: 22,
        offset: const Offset(0, 8),
        spreadRadius: -5,
      ),
      BoxShadow(
        color: _depthColor(0.09 * t),
        blurRadius: 5,
        offset: const Offset(0, 1),
        spreadRadius: -1,
      ),
    ];
  }

  /// Média posé — profondeur galerie (large, très faible).
  static List<BoxShadow> depthMedia({double strength = 1}) {
    final t = strength.clamp(0.55, 1.2);
    return [
      BoxShadow(
        color: _depthColor(0.24 * t),
        blurRadius: 26,
        offset: const Offset(0, 10),
        spreadRadius: -6,
      ),
      BoxShadow(
        color: _depthColor(0.08 * t),
        blurRadius: 3,
        offset: const Offset(0, 1),
        spreadRadius: 0,
      ),
    ];
  }

  /// Noirs / ivoires stratifiés — presque imperceptibles.
  static Color get blackBackground => FunetAppearance.instance.isDark
      ? const Color(0xFF000000)
      : FunetPalette.light.background;
  static Color get blackSurface => FunetAppearance.instance.isDark
      ? const Color(0xFF050507)
      : FunetPalette.light.surface;
  static Color get blackMedia => FunetAppearance.instance.isDark
      ? const Color(0xFF08080A)
      : const Color(0xFFF1EFE9);
  static Color get blackGlass => FunetAppearance.instance.palette.glassFill;

  /// Micro-bordure média — finition thème + teinte FUNET rare.
  static Color mediaHairline({
    double intensity = 0.22,
    double mobileFactor = 1,
  }) {
    final t = (intensity * mobileFactor).clamp(0.0, 1.0);
    final palette = FunetAppearance.instance.palette;
    return Color.lerp(
      palette.glassBorder.withOpacity(
        _dark ? 0.10 + 0.04 * t : 0.07 + 0.03 * t,
      ),
      FunetColorRoles.activeIndicator.withOpacity((_dark ? 0.14 : 0.08) * t + 0.03),
      0.28 + 0.22 * t,
    )!;
  }

  /// Niveau 2 — chrome flottant (header, digest).
  static List<BoxShadow> depthChrome({double strength = 1}) {
    final t = strength.clamp(0.7, 1.1);
    return [
      BoxShadow(
        color: _depthColor(0.18 * t),
        blurRadius: 14,
        offset: const Offset(0, 3),
        spreadRadius: -2,
      ),
    ];
  }

  // —— GLASS (verre fin — pas de BackdropFilter feed) ——

  /// Primary — header (verre + micro-reflet haut, sans blur).
  static BoxDecoration primaryGlass({BorderRadius? radius}) {
    final palette = FunetAppearance.instance.palette;
    return BoxDecoration(
      borderRadius: radius ?? BorderRadius.circular(16),
      border: Border.all(
        color: palette.glassBorder,
        width: 0.55,
      ),
      boxShadow: [
        ...depthChrome(strength: _dark ? 1 : 0.78),
        BoxShadow(
          color: FunetColorRoles.activeIndicator
              .withOpacity(_dark ? 0.022 : 0.012),
          blurRadius: 14,
          offset: Offset.zero,
          spreadRadius: -5,
        ),
      ],
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _dark
            ? const [
                Color(0x8C0E0E12),
                Color(0x78050507),
                Color(0x8A030305),
              ]
            : const [
                Color(0xFAFFFFFF),
                Color(0xF5F8F7F3),
                Color(0xF0F3F1EB),
              ],
        stops: const [0.0, 0.42, 1.0],
      ),
    );
  }

  /// Secondary — digest, cartes section (verre + micro-reflet haut).
  static BoxDecoration secondaryGlass({
    BorderRadius? radius,
    bool accentBorder = false,
    double opacityFactor = 1,
  }) {
    final t = opacityFactor.clamp(0.75, 1.0);
    final palette = FunetAppearance.instance.palette;
    final hairline = palette.glassBorder;
    final hairlineAccent = FunetColorRoles.activeIndicator
        .withOpacity(_dark ? 0.14 : 0.10);
    final source = accentBorder ? hairlineAccent : hairline;
    final borderColor = source.withOpacity(
      (source.opacity * (0.70 + 0.30 * t)).clamp(0.08, 1.0),
    );
    return BoxDecoration(
      borderRadius: radius ?? FunetRadius.cardBorder,
      border: Border.all(color: borderColor, width: 0.55),
      boxShadow: depthChrome(strength: 0.80 * t * (_dark ? 1 : 0.78)),
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _dark
            ? [
                Color.fromRGBO(16, 16, 20, (0.78 * t).clamp(0.55, 0.92)),
                Color.fromRGBO(8, 8, 10, (0.72 * t).clamp(0.50, 0.88)),
                Color.fromRGBO(4, 4, 6, (0.80 * t).clamp(0.55, 0.92)),
              ]
            : [
                Color.fromRGBO(255, 253, 249, (0.96 * t).clamp(0.86, 0.98)),
                Color.fromRGBO(248, 247, 243, (0.92 * t).clamp(0.82, 0.96)),
                Color.fromRGBO(243, 241, 235, (0.94 * t).clamp(0.84, 0.97)),
              ],
        stops: const [0.0, 0.4, 1.0],
      ),
    );
  }

  /// Micro — cercles réaction / petits contrôles.
  static Color get microGlassFill =>
      FunetAppearance.instance.palette.reactionCircleFill;
  static Color get microGlassBorder =>
      FunetAppearance.instance.palette.reactionCircleBorder;

  // —— GLOW (bleu FUNET rare = précieux) ——

  static const double glowRest = 0.22;
  static const double glowInteractive = 0.32;
  static const double glowActive = 0.40;
  static const double glowMoment = 0.46;

  static double mobileGlowFactor(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 480) return 0.80;
    if (w < 800) return 0.90;
    return 1.0;
  }

  static Color glowBorder(double intensity, {double mobileFactor = 1}) {
    return mediaHairline(intensity: intensity, mobileFactor: mobileFactor);
  }

  static List<BoxShadow> glowShadows(
    double intensity, {
    double mobileFactor = 1,
  }) {
    final t = (intensity * mobileFactor).clamp(0.0, 0.50);
    if (t < 0.04) return const [];
    return [
      BoxShadow(
        color: FunetColorRoles.activeIndicator
            .withOpacity((_dark ? 0.038 : 0.022) * t),
        blurRadius: 14,
        spreadRadius: -1,
      ),
    ];
  }

  // —— FOCUS ——

  static const double focusPrimary = 1.0;
  static const double focusSecondary = 0.86;
  static const double focusTertiary = 0.82;

  // —— MOTION ——

  static Duration entryDuration(BuildContext context) =>
      FunetMotion.duration(context, FunetMotion.standard);

  static Curve entryCurve(BuildContext context) =>
      FunetMotion.curve(context, FunetMotion.softSnap);

  static Duration interactionDuration(BuildContext context) =>
      FunetMotion.duration(context, FunetMotion.fast);

  static Curve interactionCurve(BuildContext context) =>
      FunetMotion.curve(context, FunetMotion.softSnap);

  static Duration momentDuration(BuildContext context) =>
      FunetMotion.duration(context, FunetMotion.like);

  static Curve momentCurve(BuildContext context) =>
      FunetMotion.curve(context, FunetMotion.reactionCurve);

  static double momentNeonLift(double restNeon) =>
      (restNeon + 0.07).clamp(0.0, glowActive);
}
