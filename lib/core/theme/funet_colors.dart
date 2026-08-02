import 'package:flutter/material.dart';

/// Palette officielle FUNET — noir OLED adouci, blanc, gris, bleu d’accent rare.
///
/// Le bleu de marque ([funetBlue] / [logoBlue]) ne doit pas peindre toute l’UI.
/// Préférer [FunetColorRoles] pour l’UI courante.
abstract final class FunetColors {
  // —— Fondations (noir légèrement bleuté pour moins de fatigue) ——
  static const black = Color(0xFF000000);
  static const ink = Color(0xFF05070A);
  static const surface = Color(0xFF0A0C10);
  static const surfaceSecondary = Color(0xFF11151A);
  static const surfaceElevated = Color(0xFF171B22);
  static const white = Color(0xFFFFFFFF);
  static const transparent = Color(0x00000000);

  static const background = Color(0xFF030406);

  // —— Texte ——
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB8B8B8);
  static const textMuted = Color(0xFF7A7A7A);

  // —— Bordures ——
  static const borderSubtle = Color(0x1FFFFFFF);
  static const borderStrong = Color(0x33FFFFFF);

  // —— Marque (usage restreint) ——
  static const funetBlue = Color(0xFF00A3FF);
  static const logoBlue = funetBlue;
  static const funetBlueSoft = Color(0x2E00A3FF);

  // —— États sémantiques ——
  static const liveRed = Color(0xFFE53935);
  static const successGreen = Color(0xFF2EBD59);
  static const favoriteGold = Color(0xFFFFD54F);
  static const eventPurple = Color(0xFF9B6DFF);
  static const warningAmber = Color(0xFFFFB300);
  static const likeRed = Color(0xFFFF3B5C);
  static const errorRed = liveRed;

  // —— Neutres utiles ——
  static const gray900 = Color(0xFF12151A);
  static const gray800 = Color(0xFF1A1F26);
  static const gray700 = Color(0xFF2A313A);

  // —— Alias legacy ——
  static const gold = funetBlue;
  static const goldSoft = Color(0xFF33B5FF);
  static const goldGlow = Color(0x6600A3FF);
  static const cyan = funetBlue;
  static const accent = funetBlue;
}
