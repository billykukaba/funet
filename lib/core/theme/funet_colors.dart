import 'package:flutter/material.dart';

/// Palette officielle FUNET — Midnight / Dark unique.
///
/// Source d’identité : fond noir profond + accent bleu FUNET.
/// Les alias legacy (funetBlue, cyan, white…) restent pour ne pas casser l’UI.
abstract final class FunetColors {
  FunetColors._();

  // —— Background ——
  static const Color background = Color(0xFF02070D);
  static const Color backgroundSoft = Color(0xFF050B12);

  // —— Surfaces ——
  static const Color surface = Color(0xFF07111A);
  static const Color surfaceElevated = Color(0xFF0B1722);
  static const Color surfaceHigher = Color(0xFF101D29);
  static const Color surfaceGlass = Color(0xD90A1722);
  static const Color surfaceDisabled = Color(0xFF111820);

  // —— FUNET Blue ——
  static const Color primary = Color(0xFF19A9FF);
  static const Color primaryBright = Color(0xFF39B8FF);
  static const Color primaryDeep = Color(0xFF087CC1);
  static const Color primaryContainer = Color(0xFF0A3855);
  static const Color primarySoft = Color(0x3319A9FF);

  // —— Secondary ——
  static const Color secondary = Color(0xFF76CFFF);
  static const Color secondaryContainer = Color(0xFF12364A);

  // —— Text ——
  static const Color textPrimary = Color(0xFFF5F9FC);
  static const Color textSecondary = Color(0xFFB7C4CF);
  static const Color textMuted = Color(0xFF7F909E);
  static const Color textDisabled = Color(0xFF53616D);

  // —— Borders ——
  static const Color border = Color(0xFF193042);
  static const Color borderStrong = Color(0xFF28475D);
  static const Color borderSubtle = Color(0xFF102330);
  static const Color divider = Color(0xFF102330);

  // —— Navigation ——
  static const Color navBackground = Color(0xE8050C13);

  // —— Status ——
  static const Color success = Color(0xFF35D48A);
  static const Color warning = Color(0xFFFFC857);
  static const Color error = Color(0xFFFF5C6C);
  static const Color info = Color(0xFF55BFFF);

  // —— Fondations / alias legacy (compat UI existante) ——
  static const Color black = Color(0xFF000000);
  static const Color ink = backgroundSoft;
  static const Color surfaceSecondary = surfaceHigher;
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);

  static const Color funetBlue = primary;
  static const Color logoBlue = primary;
  static const Color funetBlueSoft = primarySoft;

  static const Color liveRed = error;
  static const Color successGreen = success;
  static const Color favoriteGold = Color(0xFFFFD54F);
  static const Color eventPurple = Color(0xFF9B6DFF);
  static const Color warningAmber = warning;
  static const Color likeRed = Color(0xFFFF3B5C);
  static const Color errorRed = error;

  static const Color gray900 = Color(0xFF12151A);
  static const Color gray800 = Color(0xFF1A1F26);
  static const Color gray700 = Color(0xFF2A313A);

  static const Color gold = primary;
  static const Color goldSoft = primaryBright;
  static const Color goldGlow = Color(0x6619A9FF);
  static const Color cyan = primary;
  static const Color accent = primary;
}
