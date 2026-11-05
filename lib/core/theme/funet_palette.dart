import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Palettes officielles FUNET — Light Luxury et Midnight Luxury.
///
/// Ce n’est pas une inversion automatique : chaque thème a ses propres
/// surfaces, textes et ombres, avec le même accent FUNET Blue.
@immutable
class FunetPalette extends ThemeExtension<FunetPalette> {
  const FunetPalette({
    required this.brightness,
    required this.background,
    required this.backgroundSecondary,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceElevated,
    required this.publicationSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.border,
    required this.borderSubtle,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.active,
    required this.inactive,
    required this.success,
    required this.warning,
    required this.error,
    required this.inputFill,
    required this.buttonSecondary,
    required this.onButtonSecondary,
    required this.buttonSecondaryOutline,
    required this.navCapsuleTop,
    required this.navCapsuleMid,
    required this.navCapsuleBottom,
    required this.navBorder,
    required this.navInactive,
    required this.card,
    required this.overlay,
    required this.interactive,
    required this.reactionIcon,
    required this.reactionCircleFill,
    required this.reactionCircleBorder,
    required this.shadow,
    required this.glassFill,
    required this.glassBorder,
    required this.homeGradient,
    required this.chatGradient,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundSecondary;
  final Color surface;
  final Color surfaceSecondary;
  final Color surfaceElevated;
  final Color publicationSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color border;
  final Color borderSubtle;
  final Color divider;
  final Color accent;
  final Color onAccent;
  final Color active;
  final Color inactive;
  final Color success;
  final Color warning;
  final Color error;
  final Color inputFill;
  final Color buttonSecondary;
  final Color onButtonSecondary;
  final Color buttonSecondaryOutline;
  final Color navCapsuleTop;
  final Color navCapsuleMid;
  final Color navCapsuleBottom;
  final Color navBorder;
  final Color navInactive;
  final Color card;
  final Color overlay;
  final Color interactive;
  final Color reactionIcon;
  final Color reactionCircleFill;
  final Color reactionCircleBorder;
  final Color shadow;
  final Color glassFill;
  final Color glassBorder;
  final List<Color> homeGradient;
  final List<Color> chatGradient;

  bool get isDark => brightness == Brightness.dark;

  static FunetPalette of(BuildContext context) {
    return Theme.of(context).extension<FunetPalette>() ??
        (Theme.of(context).brightness == Brightness.dark ? midnight : light);
  }

  /// LIGHT LUXURY — blanc ivoire, gris raffinés, FUNET Blue précis.
  static const light = FunetPalette(
    brightness: Brightness.light,
    background: Color(0xFFF7F6F2),
    backgroundSecondary: Color(0xFFF1EFE9),
    surface: Color(0xFFFFFDF9),
    surfaceSecondary: Color(0xFFF4F2EC),
    surfaceElevated: Color(0xFFFFFFFF),
    publicationSurface: Color(0xFFFFFDF9),
    textPrimary: Color(0xFF161616),
    textSecondary: Color(0xFF5C5A56),
    textMuted: Color(0xFF8A8780),
    textDisabled: Color(0xFFB2AEA6),
    iconPrimary: Color(0xFF1C1C1C),
    iconSecondary: Color(0xFF6B6964),
    border: Color(0xD9E6E2D8),
    borderSubtle: Color(0x1A000000),
    divider: Color(0xFFE8E4DB),
    accent: FunetColors.funetBlue,
    onAccent: FunetColors.white,
    active: FunetColors.funetBlue,
    inactive: Color(0xFF7A7872),
    success: FunetColors.successGreen,
    warning: FunetColors.warningAmber,
    error: Color(0xFFD32F2F),
    inputFill: Color(0xFFF3F1EB),
    buttonSecondary: Color(0xFF171717),
    onButtonSecondary: Color(0xFFF7F6F2),
    buttonSecondaryOutline: Color(0xD9161616),
    navCapsuleTop: Color(0xF5FFFFFF),
    navCapsuleMid: Color(0xF2F7F6F2),
    navCapsuleBottom: Color(0xEEF1EFE9),
    navBorder: Color(0x24161616),
    navInactive: Color(0xFF3F3E3B),
    card: Color(0xFFFFFDF9),
    overlay: Color(0x66000000),
    interactive: Color(0x1400A3FF),
    reactionIcon: Color(0xFF2A2A2A),
    reactionCircleFill: Color(0x0F000000),
    reactionCircleBorder: Color(0x1A000000),
    shadow: Color(0x1A000000),
    glassFill: Color(0xE6FFFDF9),
    glassBorder: Color(0x1F000000),
    homeGradient: [
      Color(0xFFF8F7F3),
      Color(0xFFF4F2EC),
      Color(0xFFF7F6F2),
    ],
    chatGradient: [
      Color(0xFFF8F7F3),
      Color(0xFFF2F0EA),
      Color(0xFFEDEAE3),
    ],
  );

  /// MIDNIGHT LUXURY — noir profond stratifié, texte blanc doux.
  static const midnight = FunetPalette(
    brightness: Brightness.dark,
    background: FunetColors.background,
    backgroundSecondary: FunetColors.ink,
    surface: FunetColors.surface,
    surfaceSecondary: FunetColors.surfaceSecondary,
    surfaceElevated: FunetColors.surfaceElevated,
    publicationSurface: Color(0xFF050507),
    textPrimary: Color(0xFFF4F5F7),
    textSecondary: FunetColors.textSecondary,
    textMuted: FunetColors.textMuted,
    textDisabled: Color(0xFF5C5C5C),
    iconPrimary: Color(0xFFF4F5F7),
    iconSecondary: Color(0xB8FFFFFF),
    border: Color(0x24FFFFFF),
    borderSubtle: Color(0x14FFFFFF),
    divider: Color(0x14FFFFFF),
    accent: FunetColors.funetBlue,
    onAccent: FunetColors.white,
    active: FunetColors.funetBlue,
    inactive: Color(0x8CFFFFFF),
    success: FunetColors.successGreen,
    warning: FunetColors.warningAmber,
    error: FunetColors.liveRed,
    inputFill: Color(0x0FFFFFFF),
    buttonSecondary: FunetColors.white,
    onButtonSecondary: FunetColors.black,
    buttonSecondaryOutline: Color(0xD9FFFFFF),
    navCapsuleTop: Color(0xB8141418),
    navCapsuleMid: Color(0xA80C0C10),
    navCapsuleBottom: Color(0xB0060608),
    navBorder: Color(0x24FFFFFF),
    navInactive: Color(0xC7FFFFFF),
    card: FunetColors.surface,
    overlay: Color(0x8C000000),
    interactive: Color(0x1400A3FF),
    reactionIcon: FunetColors.white,
    reactionCircleFill: Color(0x18000000),
    reactionCircleBorder: Color(0x1CFFFFFF),
    shadow: Color(0x8C000000),
    glassFill: Color(0xB00A0A0C),
    glassBorder: Color(0x1AFFFFFF),
    homeGradient: [
      Color(0xFF07070A),
      Color(0xFF000000),
      Color(0xFF030305),
    ],
    chatGradient: [
      Color(0xFF0B1220),
      Color(0xFF05070A),
      Color(0xFF020406),
    ],
  );

  @override
  FunetPalette copyWith({
    Brightness? brightness,
    Color? background,
    Color? backgroundSecondary,
    Color? surface,
    Color? surfaceSecondary,
    Color? surfaceElevated,
    Color? publicationSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textDisabled,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? border,
    Color? borderSubtle,
    Color? divider,
    Color? accent,
    Color? onAccent,
    Color? active,
    Color? inactive,
    Color? success,
    Color? warning,
    Color? error,
    Color? inputFill,
    Color? buttonSecondary,
    Color? onButtonSecondary,
    Color? buttonSecondaryOutline,
    Color? navCapsuleTop,
    Color? navCapsuleMid,
    Color? navCapsuleBottom,
    Color? navBorder,
    Color? navInactive,
    Color? card,
    Color? overlay,
    Color? interactive,
    Color? reactionIcon,
    Color? reactionCircleFill,
    Color? reactionCircleBorder,
    Color? shadow,
    Color? glassFill,
    Color? glassBorder,
    List<Color>? homeGradient,
    List<Color>? chatGradient,
  }) {
    return FunetPalette(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      surface: surface ?? this.surface,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      publicationSurface: publicationSurface ?? this.publicationSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      active: active ?? this.active,
      inactive: inactive ?? this.inactive,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      inputFill: inputFill ?? this.inputFill,
      buttonSecondary: buttonSecondary ?? this.buttonSecondary,
      onButtonSecondary: onButtonSecondary ?? this.onButtonSecondary,
      buttonSecondaryOutline:
          buttonSecondaryOutline ?? this.buttonSecondaryOutline,
      navCapsuleTop: navCapsuleTop ?? this.navCapsuleTop,
      navCapsuleMid: navCapsuleMid ?? this.navCapsuleMid,
      navCapsuleBottom: navCapsuleBottom ?? this.navCapsuleBottom,
      navBorder: navBorder ?? this.navBorder,
      navInactive: navInactive ?? this.navInactive,
      card: card ?? this.card,
      overlay: overlay ?? this.overlay,
      interactive: interactive ?? this.interactive,
      reactionIcon: reactionIcon ?? this.reactionIcon,
      reactionCircleFill: reactionCircleFill ?? this.reactionCircleFill,
      reactionCircleBorder: reactionCircleBorder ?? this.reactionCircleBorder,
      shadow: shadow ?? this.shadow,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      homeGradient: homeGradient ?? this.homeGradient,
      chatGradient: chatGradient ?? this.chatGradient,
    );
  }

  @override
  FunetPalette lerp(ThemeExtension<FunetPalette>? other, double t) {
    if (other is! FunetPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> g(List<Color> a, List<Color> b) {
      final n = a.length < b.length ? a.length : b.length;
      return [
        for (var i = 0; i < n; i++) Color.lerp(a[i], b[i], t)!,
      ];
    }

    return FunetPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: c(background, other.background),
      backgroundSecondary: c(backgroundSecondary, other.backgroundSecondary),
      surface: c(surface, other.surface),
      surfaceSecondary: c(surfaceSecondary, other.surfaceSecondary),
      surfaceElevated: c(surfaceElevated, other.surfaceElevated),
      publicationSurface: c(publicationSurface, other.publicationSurface),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textMuted: c(textMuted, other.textMuted),
      textDisabled: c(textDisabled, other.textDisabled),
      iconPrimary: c(iconPrimary, other.iconPrimary),
      iconSecondary: c(iconSecondary, other.iconSecondary),
      border: c(border, other.border),
      borderSubtle: c(borderSubtle, other.borderSubtle),
      divider: c(divider, other.divider),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      active: c(active, other.active),
      inactive: c(inactive, other.inactive),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      error: c(error, other.error),
      inputFill: c(inputFill, other.inputFill),
      buttonSecondary: c(buttonSecondary, other.buttonSecondary),
      onButtonSecondary: c(onButtonSecondary, other.onButtonSecondary),
      buttonSecondaryOutline:
          c(buttonSecondaryOutline, other.buttonSecondaryOutline),
      navCapsuleTop: c(navCapsuleTop, other.navCapsuleTop),
      navCapsuleMid: c(navCapsuleMid, other.navCapsuleMid),
      navCapsuleBottom: c(navCapsuleBottom, other.navCapsuleBottom),
      navBorder: c(navBorder, other.navBorder),
      navInactive: c(navInactive, other.navInactive),
      card: c(card, other.card),
      overlay: c(overlay, other.overlay),
      interactive: c(interactive, other.interactive),
      reactionIcon: c(reactionIcon, other.reactionIcon),
      reactionCircleFill: c(reactionCircleFill, other.reactionCircleFill),
      reactionCircleBorder: c(reactionCircleBorder, other.reactionCircleBorder),
      shadow: c(shadow, other.shadow),
      glassFill: c(glassFill, other.glassFill),
      glassBorder: c(glassBorder, other.glassBorder),
      homeGradient: g(homeGradient, other.homeGradient),
      chatGradient: g(chatGradient, other.chatGradient),
    );
  }
}
