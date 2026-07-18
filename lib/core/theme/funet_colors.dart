import 'package:flutter/material.dart';

/// FUNET brand tokens — noir OLED, blanc, bleu logo (usage **restreint**).
///
/// Pour l’UI courante, préférer [FunetColorRoles] :
/// surfaces neutres, contours gris/blanc, bleu uniquement pour
/// onglet actif, CTA principal, focus, Jarvis, badges, etc.
abstract final class FunetColors {
  /// Logo blue — marque ; ne pas peindre toute l’UI avec.
  static const logoBlue = Color(0xFF00A3FF);

  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);

  static const background = black;
  static const surface = Color(0xFF0A0A0A);

  /// Neutres utiles (hors bleu).
  static const gray900 = Color(0xFF121212);
  static const gray800 = Color(0xFF1A1A1A);
  static const gray700 = Color(0xFF2A2A2A);

  /// Legacy aliases (compat). Nouveaux écrans → [FunetColorRoles].
  static const gold = logoBlue;
  static const goldSoft = Color(0xFF33B5FF);
  static const goldGlow = Color(0x6600A3FF);

  /// Alias historique — préférer [FunetColorRoles.activeIndicator] ou neutres.
  static const cyan = logoBlue;
  static const accent = logoBlue;
}
