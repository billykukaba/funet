import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

class FunetTheme {
  const FunetTheme._();

  static ThemeData get darkTheme {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FunetColors.logoBlue,
      onPrimary: FunetColors.white,
      secondary: FunetColors.black,
      onSecondary: FunetColors.white,
      error: Color(0xFFFF5252),
      onError: FunetColors.white,
      surface: FunetColors.surface,
      onSurface: FunetColors.white,
    );

    return _buildTheme(scheme, scaffoldColor: FunetColors.background);
  }

  static ThemeData get lightTheme {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: FunetColors.logoBlue,
      onPrimary: FunetColors.white,
      secondary: FunetColors.black,
      onSecondary: FunetColors.white,
      error: Color(0xFFD32F2F),
      onError: FunetColors.white,
      surface: FunetColors.white,
      onSurface: FunetColors.black,
    );

    return _buildTheme(scheme, scaffoldColor: FunetColors.white);
  }

  static ThemeData _buildTheme(ColorScheme scheme,
      {required Color scaffoldColor}) {
    final isDark = scheme.brightness == Brightness.dark;
    final onSurface = scheme.onSurface;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldColor,
      textTheme:
          (isDark ? Typography.whiteMountainView : Typography.blackMountainView)
              .apply(
        bodyColor: onSurface.withOpacity(0.96),
        displayColor: onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: onSurface,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      cardTheme: CardTheme(
        color: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: onSurface.withOpacity(isDark ? 0.06 : 0.04),
        side: BorderSide(
          color: isDark
              ? FunetColorRoles.neutralBorderSubtle
              : onSurface.withOpacity(0.12),
        ),
        labelStyle: TextStyle(color: onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xCC0A0A0A)
            : FunetColors.white.withOpacity(0.96),
        // Bleu réservé à l’onglet actif uniquement.
        indicatorColor: FunetColorRoles.brandAccentSoft,
        elevation: 2,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FunetColorRoles.activeIndicator);
          }
          return IconThemeData(color: onSurface.withOpacity(0.72));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? onSurface : onSurface.withOpacity(0.7),
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: FunetColors.white,
          backgroundColor: FunetColors.logoBlue,
        ),
      ),
    );
  }
}
