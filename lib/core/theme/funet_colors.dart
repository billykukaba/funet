import 'package:flutter/material.dart';

/// Palette officielle FUNET — Design Language V1.
///
/// ## Rôles couleur
/// - **Noir** : fond principal et surfaces profondes.
/// - **Blanc** : contenu, texte, CTA secondaires.
/// - **Bleu** ([funetBlue]) : interaction / actif / Jarvis / CTA primaire.
/// - **Or** ([signatureGold] / [favoriteGold]) : signature premium **rare**
///   (favoris, badges premium, distinctions) — jamais omniprésent.
///
/// Préférer [FunetColorRoles] pour l’UI courante.
abstract final class FunetColors {
  // —— Fondations — fond principal noir profond premium (uniforme) ——
  static const black = Color(0xFF000000);
  static const ink = Color(0xFF000000);
  static const surface = Color(0xFF0A0A0A);
  static const surfaceSecondary = Color(0xFF121212);
  static const surfaceElevated = Color(0xFF1A1A1A);
  static const white = Color(0xFFFFFFFF);
  static const transparent = Color(0x00000000);

  /// Fond principal FUNET — noir profond, sans dégradé ni texture.
  static const background = Color(0xFF000000);

  // —— Texte ——
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB8B8B8);
  static const textMuted = Color(0xFF7A7A7A);

  // —— Bordures ——
  static const borderSubtle = Color(0x1FFFFFFF);
  static const borderStrong = Color(0x33FFFFFF);

  // —— Bleu interactif (fonctionnel) ——
  static const funetBlue = Color(0xFF00A3FF);
  static const logoBlue = funetBlue;
  static const funetBlueSoft = Color(0x2E00A3FF);

  /// Alias bleu explicites (pas de confusion avec l’or).
  static const cyan = funetBlue;
  static const accent = funetBlue;

  // —— Or — signature premium rare ——
  /// Or principal — favoris, premium, distinctions.
  static const favoriteGold = Color(0xFFE8C547);

  /// Signature or FUNET (identique à [favoriteGold]).
  static const signatureGold = favoriteGold;

  /// Or doux — highlights / glows premium contrôlés.
  static const goldSoft = Color(0xFFFFE08A);

  /// Glow or discret.
  static const goldGlow = Color(0x66E8C547);

  /// Alias or officiel — **véritable or**, plus un alias bleu.
  static const gold = signatureGold;

  // —— États sémantiques ——
  static const liveRed = Color(0xFFE53935);
  static const successGreen = Color(0xFF2EBD59);
  static const eventPurple = Color(0xFF9B6DFF);
  static const warningAmber = Color(0xFFFFB300);
  static const likeRed = Color(0xFFFF3B5C);
  static const errorRed = liveRed;

  // —— Neutres utiles ——
  static const gray900 = Color(0xFF12151A);
  static const gray800 = Color(0xFF1A1F26);
  static const gray700 = Color(0xFF2A313A);
}
