import 'package:flutter/material.dart';

/// Tokens CONTENT SCALE — présence visuelle des médias Home.
///
/// Forme / structure inchangées ; uniquement largeur, hauteur, marges, rails.
/// FuTexte exclu — traité dans une étape dédiée.
abstract final class HomeContentScale {
  // —— Marges feed (symétriques G/D) ——

  /// Mobile — respiration minimale premium.
  static const double feedPadNarrow = 2;

  /// Très petit écran (<360).
  static const double feedPadCompact = 2;

  /// Desktop — largeur max élégante, marges réduites.
  static const double feedPadWide = 12;

  /// Espace entre grandes publications.
  static const double feedPostGap = 48;

  // —— Photo simple ——

  /// Hauteur = largeur × facteur (`BoxFit.cover`, pas d'étirement).
  /// Legacy ≈ 0.5625 · immersion 0.78.
  static const double photoHeightFactor = 0.88;

  /// Galerie Fusion / 2 photos (largeur ÷ hauteur).
  static double get galleryAspectRatio => 1 / photoHeightFactor;

  static double photoHeightForWidth(double width) =>
      width * photoHeightFactor;

  // —— Video (hauteur seule — ratio cover inchangé) ——

  /// `mediaH = mediaW / videoAspectRatio` — plus bas = plus haut.
  /// Legacy 16/9 ≈ 0.5625h · immersion 4/3 ≈ 0.75h.
  static const double videoAspectRatio = 1.14;

  // —— Discovert ——

  /// Plus immersif que 16/9, forme DiscovertContent inchangée.
  static const double discovertAspectRatio = 1.20;

  // —— Rails horizontaux (Short Live / Flow / Annonces) ——

  /// Espace entre cartes du rail.
  static const double shortRailGap = 14;

  /// Première carte légèrement dominante (peek / envie de swipe).
  static const double shortRailLeadScale = 1.05;

  static ({double width, double height}) shortRailMetrics(
    BuildContext context,
  ) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 900) return (width: 210.0, height: 336.0);
    if (w < 400) return (width: 168.0, height: 268.0);
    return (width: 188.0, height: 300.0);
  }
}
