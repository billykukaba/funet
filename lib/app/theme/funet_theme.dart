import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

class FunetTheme {
  const FunetTheme._();

  static ThemeData get darkTheme {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FunetColors.gold,
      onPrimary: Color(0xFF050505),
      secondary: FunetColors.goldSoft,
      onSecondary: Color(0xFF050505),
      error: Color(0xFFFF5252),
      onError: Colors.white,
      surface: FunetColors.surface,
      onSurface: FunetColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: FunetColors.background,
      textTheme: Typography.whiteMountainView.apply(
        bodyColor: FunetColors.white.withOpacity(0.96),
        displayColor: FunetColors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: FunetColors.white,
        titleTextStyle: TextStyle(
          color: FunetColors.white,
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
        backgroundColor: FunetColors.white.withOpacity(0.06),
        side: BorderSide(color: FunetColors.gold.withOpacity(0.15)),
        labelStyle: const TextStyle(color: FunetColors.white),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xCC0A0A0A),
        indicatorColor: FunetColors.gold.withOpacity(0.28),
        elevation: 2,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FunetColors.gold);
          }
          return IconThemeData(color: FunetColors.white.withOpacity(0.72));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? FunetColors.white : FunetColors.white.withOpacity(0.7),
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: FunetColors.background,
          backgroundColor: FunetColors.gold,
        ),
      ),
    );
  }
}
