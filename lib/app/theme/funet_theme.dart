import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// ===============================================================
/// FUNET — SINGLE OFFICIAL THEME
/// ===============================================================
///
/// Règle fondamentale :
/// FUNET possède UNE SEULE identité visuelle.
///
/// - Dark / Midnight only
/// - Deep black background
/// - FUNET blue neon accent
/// - Premium glass surfaces
/// - Thin borders
/// - White primary typography
/// - Cool grey secondary typography
/// - Consistent radii
/// - Consistent interaction states
///
/// Ce fichier est le point central du thème visuel FUNET.
/// Les composants doivent réutiliser Theme.of(context) et
/// FunetThemeTokens au lieu d'inventer leurs propres couleurs.
///
/// Palette / rayons : [FunetColors] + [FunetRadii] (core/theme).
/// ===============================================================
class FunetTheme {
  FunetTheme._();

  /// Retourne l'unique ThemeData officiel de FUNET.
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // -----------------------------------------------------------
      // GLOBAL COLORS
      // -----------------------------------------------------------

      colorScheme: _colorScheme,

      scaffoldBackgroundColor: FunetColors.background,

      canvasColor: FunetColors.background,

      splashFactory: InkSparkle.splashFactory,

      // -----------------------------------------------------------
      // TYPOGRAPHY
      // -----------------------------------------------------------

      fontFamily: 'Roboto',

      textTheme: _textTheme,

      // Transitions inchangées (fondation UX, pas géométrie publications).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),

      // -----------------------------------------------------------
      // APP BAR
      // -----------------------------------------------------------

      appBarTheme: AppBarTheme(
        backgroundColor: FunetColors.background.withValues(alpha: 0.92),
        foregroundColor: FunetColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.25,
        ),
        iconTheme: const IconThemeData(
          color: FunetColors.textPrimary,
          size: 23,
        ),
      ),

      // -----------------------------------------------------------
      // ICONS
      // -----------------------------------------------------------

      iconTheme: const IconThemeData(
        color: FunetColors.textPrimary,
        size: 24,
      ),

      // -----------------------------------------------------------
      // DIVIDERS
      // -----------------------------------------------------------

      dividerTheme: const DividerThemeData(
        color: FunetColors.divider,
        thickness: 0.6,
        space: 0,
      ),

      // -----------------------------------------------------------
      // CARDS
      // -----------------------------------------------------------

      cardTheme: CardThemeData(
        color: FunetColors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: 0.35),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadii.card),
          side: const BorderSide(
            color: FunetColors.border,
            width: 0.8,
          ),
        ),
      ),

      // -----------------------------------------------------------
      // DIALOGS
      // -----------------------------------------------------------

      dialogTheme: DialogThemeData(
        backgroundColor: FunetColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadii.dialog),
          side: const BorderSide(
            color: FunetColors.borderStrong,
            width: 0.8,
          ),
        ),
        titleTextStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: FunetColors.textSecondary,
          fontSize: 15,
          height: 1.45,
        ),
      ),

      // -----------------------------------------------------------
      // INPUTS
      // -----------------------------------------------------------

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: FunetColors.surfaceGlass,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          color: FunetColors.textMuted,
          fontSize: 15,
        ),
        labelStyle: const TextStyle(
          color: FunetColors.textSecondary,
        ),
        floatingLabelStyle: const TextStyle(
          color: FunetColors.primary,
        ),
        prefixIconColor: FunetColors.textSecondary,
        suffixIconColor: FunetColors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FunetRadii.input),
          borderSide: const BorderSide(
            color: FunetColors.border,
            width: 0.8,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FunetRadii.input),
          borderSide: const BorderSide(
            color: FunetColors.border,
            width: 0.8,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FunetRadii.input),
          borderSide: const BorderSide(
            color: FunetColors.primary,
            width: 1.1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FunetRadii.input),
          borderSide: const BorderSide(
            color: FunetColors.error,
            width: 0.9,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FunetRadii.input),
          borderSide: const BorderSide(
            color: FunetColors.error,
            width: 1.1,
          ),
        ),
      ),

      // -----------------------------------------------------------
      // BUTTONS
      // -----------------------------------------------------------

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: FunetColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FunetRadii.button),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: FunetColors.textPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          side: const BorderSide(
            color: FunetColors.borderStrong,
            width: 0.9,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FunetRadii.button),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: FunetColors.primary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(FunetRadii.buttonSmall),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // -----------------------------------------------------------
      // ICON BUTTONS
      // -----------------------------------------------------------

      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(
            FunetColors.textPrimary,
          ),
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              if (states.contains(WidgetState.pressed)) {
                return FunetColors.primary.withValues(alpha: 0.16);
              }
              if (states.contains(WidgetState.hovered)) {
                return FunetColors.primary.withValues(alpha: 0.10);
              }
              return Colors.transparent;
            },
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                FunetRadii.buttonSmall,
              ),
            ),
          ),
        ),
      ),

      // -----------------------------------------------------------
      // CHIPS
      // -----------------------------------------------------------

      chipTheme: ChipThemeData(
        backgroundColor: FunetColors.surface,
        selectedColor: FunetColors.primary.withValues(alpha: 0.18),
        disabledColor: FunetColors.surfaceDisabled,
        side: const BorderSide(
          color: FunetColors.border,
          width: 0.8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadii.chip),
        ),
        labelStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: FunetColors.textSecondary,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 7,
        ),
      ),

      // -----------------------------------------------------------
      // BOTTOM NAVIGATION
      // -----------------------------------------------------------

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: FunetColors.navBackground,
        selectedItemColor: FunetColors.primary,
        unselectedItemColor: FunetColors.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedLabelStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
      ),

      // -----------------------------------------------------------
      // NAVIGATION BAR — MATERIAL 3
      // -----------------------------------------------------------

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: FunetColors.navBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: FunetColors.primary.withValues(alpha: 0.16),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) {
          if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: FunetColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              );
            }
            return const TextStyle(
              color: FunetColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            );
          },
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) {
          if (states.contains(WidgetState.selected)) {
              return const IconThemeData(
                color: FunetColors.primary,
                size: 22,
              );
            }
            return const IconThemeData(
              color: FunetColors.textSecondary,
              size: 22,
            );
          },
        ),
      ),

      // -----------------------------------------------------------
      // FLOATING ACTION BUTTON
      // -----------------------------------------------------------

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: FunetColors.surfaceElevated,
        foregroundColor: FunetColors.textPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: CircleBorder(
          side: BorderSide(
            color: FunetColors.borderStrong,
            width: 0.9,
          ),
        ),
      ),

      // -----------------------------------------------------------
      // POPUP MENUS
      // -----------------------------------------------------------

      popupMenuTheme: PopupMenuThemeData(
        color: FunetColors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadii.menu),
          side: const BorderSide(
            color: FunetColors.borderStrong,
            width: 0.8,
          ),
        ),
        textStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 14,
        ),
      ),

      // -----------------------------------------------------------
      // SNACKBARS
      // -----------------------------------------------------------

      snackBarTheme: SnackBarThemeData(
        backgroundColor: FunetColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 14,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FunetRadii.button),
          side: const BorderSide(
            color: FunetColors.borderStrong,
            width: 0.8,
          ),
        ),
      ),

      // -----------------------------------------------------------
      // PROGRESS INDICATORS
      // -----------------------------------------------------------

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: FunetColors.primary,
        linearTrackColor: FunetColors.surface,
        circularTrackColor: FunetColors.surface,
      ),

      // -----------------------------------------------------------
      // SELECTION / CURSOR
      // -----------------------------------------------------------

      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: FunetColors.primary,
        selectionColor: FunetColors.primarySoft,
        selectionHandleColor: FunetColors.primary,
      ),

      // -----------------------------------------------------------
      // TOOLTIP
      // -----------------------------------------------------------

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: FunetColors.surfaceElevated,
          borderRadius: BorderRadius.circular(FunetRadii.buttonSmall),
          border: Border.all(
            color: FunetColors.borderStrong,
            width: 0.8,
          ),
        ),
        textStyle: const TextStyle(
          color: FunetColors.textPrimary,
          fontSize: 12,
        ),
      ),

      // -----------------------------------------------------------
      // CUSTOM FUNET TOKENS
      // -----------------------------------------------------------

      extensions: const <ThemeExtension<dynamic>>[
        FunetThemeTokens(),
      ],
    );
  }

  /// Alias unique — aucun thème clair.
  static ThemeData get darkTheme => theme;

  /// Alias unique — aucun thème clair.
  static ThemeData get lightTheme => theme;

  // =============================================================
  // COLOR SCHEME
  // =============================================================

  static const ColorScheme _colorScheme = ColorScheme.dark(
    primary: FunetColors.primary,
    onPrimary: Colors.white,
    primaryContainer: FunetColors.primaryContainer,
    onPrimaryContainer: Colors.white,
    secondary: FunetColors.secondary,
    onSecondary: Colors.white,
    secondaryContainer: FunetColors.secondaryContainer,
    onSecondaryContainer: Colors.white,
    surface: FunetColors.surface,
    onSurface: FunetColors.textPrimary,
    error: FunetColors.error,
    onError: Colors.white,
    surfaceContainerHighest: FunetColors.surfaceElevated,
  );

  // =============================================================
  // TYPOGRAPHY
  // =============================================================

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.1,
    ),
    displayMedium: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.12,
    ),
    displaySmall: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      height: 1.15,
    ),
    headlineLarge: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    headlineMedium: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    ),
    headlineSmall: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    titleSmall: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 16,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      color: FunetColors.textSecondary,
      fontSize: 14,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      color: FunetColors.textMuted,
      fontSize: 12,
      height: 1.35,
    ),
    labelLarge: TextStyle(
      color: FunetColors.textPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      color: FunetColors.textSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      color: FunetColors.textMuted,
      fontSize: 11,
      fontWeight: FontWeight.w500,
    ),
  );
}

// =================================================================
// FUNET THEME TOKENS
// =================================================================

@immutable
class FunetThemeTokens extends ThemeExtension<FunetThemeTokens> {
  const FunetThemeTokens();

  // ---------------------------------------------------------------
  // GLASS
  // ---------------------------------------------------------------

  Color get glassBackground => const Color(0xD90A1722);

  Color get glassBorder => FunetColors.border;

  double get glassOpacity => 0.85;

  // ---------------------------------------------------------------
  // PUBLICATION
  // ---------------------------------------------------------------

  Color get publicationBackground => FunetColors.surface;

  Color get publicationBorder => FunetColors.border;

  Color get publicationAccent => FunetColors.primary;

  double get publicationRadius => FunetRadii.media;

  // ---------------------------------------------------------------
  // REACTION
  // ---------------------------------------------------------------

  Color get reactionBackground => const Color(0xD90A1722);

  Color get reactionBorder => FunetColors.borderStrong;

  Color get reactionActive => FunetColors.primary;

  double get reactionOpacity => 0.85;

  double get reactionCircleSize => 46.0;

  double get reactionIconSize => 23.0;

  double get reactionVerticalSpacing => 16.0;

  // ---------------------------------------------------------------
  // FEED
  // ---------------------------------------------------------------

  double get feedHorizontalPadding => 16.0;

  double get feedPostGap => 32.0;

  // ---------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------

  Color get navigationBackground => FunetColors.navBackground;

  Color get navigationActive => FunetColors.primary;

  Color get navigationInactive => FunetColors.textSecondary;

  // ---------------------------------------------------------------
  // COPY
  // ---------------------------------------------------------------

  @override
  FunetThemeTokens copyWith() {
    return const FunetThemeTokens();
  }

  @override
  FunetThemeTokens lerp(
    covariant ThemeExtension<FunetThemeTokens>? other,
    double t,
  ) {
    if (other is! FunetThemeTokens) {
      return this;
    }
    return const FunetThemeTokens();
  }
}

// =================================================================
// EXTENSION
// =================================================================

extension FunetThemeContext on BuildContext {
  FunetThemeTokens get funetTokens {
    return Theme.of(this).extension<FunetThemeTokens>() ??
        const FunetThemeTokens();
  }
}
