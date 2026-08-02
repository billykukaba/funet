import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_typography.dart';

class FunetTheme {
  const FunetTheme._();

  static ThemeData get darkTheme {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: FunetColors.funetBlue,
      onPrimary: FunetColors.white,
      secondary: FunetColors.surfaceElevated,
      onSecondary: FunetColors.white,
      error: FunetColors.liveRed,
      onError: FunetColors.white,
      surface: FunetColors.surface,
      onSurface: FunetColors.white,
    );

    return _buildTheme(scheme, scaffoldColor: FunetColors.background);
  }

  static ThemeData get lightTheme {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: FunetColors.funetBlue,
      onPrimary: FunetColors.white,
      secondary: FunetColorRoles.lightSurfaceElevated,
      onSecondary: FunetColors.black,
      error: Color(0xFFD32F2F),
      onError: FunetColors.white,
      surface: FunetColors.white,
      onSurface: FunetColors.black,
    );

    return _buildTheme(scheme, scaffoldColor: FunetColorRoles.lightBackground);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme, {
    required Color scaffoldColor,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final onSurface = scheme.onSurface;
    final muted =
        isDark ? FunetColorRoles.textMuted : FunetColorRoles.lightTextSecondary;
    final border = isDark
        ? FunetColorRoles.neutralBorderSubtle
        : FunetColorRoles.lightBorder;
    final fieldFill = isDark
        ? FunetColorRoles.neutralSurface
        : Colors.black.withOpacity(0.04);
    final textTheme = FunetTypography.data(dark: isDark);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldColor,
      dividerColor:
          isDark ? FunetColorRoles.divider : FunetColorRoles.lightBorder,
      textTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 52,
        foregroundColor: onSurface,
        titleTextStyle: FunetTypography.titleMedium(color: onSurface),
        iconTheme: IconThemeData(color: onSurface.withOpacity(0.85)),
      ),
      cardTheme: CardTheme(
        color: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: FunetRadius.cardBorder),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadius.radiusMedium),
        ),
        backgroundColor: onSurface.withOpacity(isDark ? 0.06 : 0.04),
        selectedColor: FunetColorRoles.brandAccentSoft,
        side: BorderSide(color: border),
        labelStyle: TextStyle(color: onSurface),
        secondaryLabelStyle: TextStyle(color: muted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark
            ? const Color(0xE605070A)
            : FunetColors.white.withOpacity(0.96),
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 58,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: FunetColorRoles.activeIconColor);
          }
          return IconThemeData(color: onSurface.withOpacity(0.72));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? FunetColorRoles.activeIndicator
                : onSurface.withOpacity(0.7),
            fontSize: 12,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: FunetColorRoles.onPrimaryAction,
          backgroundColor: FunetColorRoles.primaryAction,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          side: BorderSide(color: onSurface.withOpacity(0.85)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onSurface.withOpacity(0.85),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: FunetRadius.inputBorder,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: FunetRadius.inputBorder,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: FunetRadius.inputBorder,
          borderSide: const BorderSide(
            color: FunetColorRoles.activeNavBorder,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: FunetRadius.inputBorder,
          borderSide:
              const BorderSide(color: FunetColorRoles.destructiveAction),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: FunetRadius.inputBorder,
          borderSide: const BorderSide(
            color: FunetColorRoles.destructiveAction,
            width: 1.4,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FunetColorRoles.activeIndicator,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FunetColorRoles.onPrimaryAction;
          }
          return onSurface.withOpacity(0.7);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return FunetColorRoles.activeIndicator;
          }
          return onSurface.withOpacity(0.2);
        }),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FunetColorRoles.primaryAction,
        foregroundColor: FunetColorRoles.onPrimaryAction,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? FunetColors.surfaceElevated
            : FunetColorRoles.lightSurfaceElevated,
        contentTextStyle: TextStyle(color: onSurface),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: FunetColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: FunetRadius.sheetTop),
        showDragHandle: true,
        dragHandleColor: FunetColorRoles.neutralBorder,
      ),
      dialogTheme: DialogTheme(
        backgroundColor: FunetColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: FunetRadius.cardBorder),
      ),
    );
  }
}
