import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Hiérarchie typographique FUNET Premium Design System V1.
abstract final class FunetTypography {
  static const String? fontFamily = null; // plateforme / thème

  static TextStyle displayLarge({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.4,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle displayMedium({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.3,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle titleLarge({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle titleMedium({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle titleSmall({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle bodyLarge({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle bodyMedium({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle bodySmall({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: color ?? FunetColorRoles.textSecondary,
      );

  static TextStyle labelLarge({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextStyle labelMedium({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: color ?? FunetColorRoles.textSecondary,
      );

  static TextStyle labelSmall({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
        color: color ?? FunetColorRoles.textMuted,
      );

  /// Wordmark FUNET — en-tête Home.
  static TextStyle brandWordmark({Color? color}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 26,
        fontWeight: FontWeight.w300,
        height: 1,
        letterSpacing: 1.2,
        color: color ?? FunetColorRoles.textPrimary,
      );

  static TextTheme data({required bool dark}) {
    final primary =
        dark ? FunetColorRoles.textPrimary : FunetColorRoles.lightTextPrimary;
    final secondary = dark
        ? FunetColorRoles.textSecondary
        : FunetColorRoles.lightTextSecondary;
    return TextTheme(
      displayLarge: displayLarge(color: primary),
      displayMedium: displayMedium(color: primary),
      titleLarge: titleLarge(color: primary),
      titleMedium: titleMedium(color: primary),
      titleSmall: titleSmall(color: primary),
      bodyLarge: bodyLarge(color: primary),
      bodyMedium: bodyMedium(color: primary),
      bodySmall: bodySmall(color: secondary),
      labelLarge: labelLarge(color: primary),
      labelMedium: labelMedium(color: secondary),
      labelSmall: labelSmall(color: secondary),
    );
  }
}
