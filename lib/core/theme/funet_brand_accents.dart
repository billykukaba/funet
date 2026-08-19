import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Accents graphiques FUNET — coins publication + Live.
///
/// Publications Home : bleu néon (jamais Futexte).
/// Live en direct : rouge premium aux coins.
abstract final class FunetBrandAccents {
  /// Bleu néon signature — coins de publication (pas Futexte).
  static const Color blue = Color(0xFF00F0FF);

  /// Halo néon discret sous le trait.
  static const Color blueGlow = Color(0x9900F0FF);

  /// Alias lisibilité Story / anneaux (même famille néon).
  static const Color storyBlue = blue;

  /// Rouge Live en direct — coins uniquement.
  static const Color liveCorner = Color(0xFFFF3B55);

  static const Color liveCornerGlow = Color(0x99FF3B55);

  /// Trait Story — fin mais clairement visible sur noir.
  static const double storyStroke = 2.0;

  /// Espace entre le ring Story (bleu) et le ring profil (vert).
  static const double storyProfileGap = 6.0;

  /// Trait des coins publication / live.
  static const double cornerStroke = 1.45;

  /// Longueur d’un segment de coin (proportionnelle, bornée).
  static double cornerLengthFor(double minSide) {
    return (minSide * 0.11).clamp(14.0, 28.0);
  }

  /// Inset léger pour que le trait ne soit pas coupé par le clip.
  static const double cornerInset = 1.0;

  /// Token legacy — pointe vers le néon actif UI.
  static Color get brandBlue => FunetColorRoles.activeIndicator;
}

/// Styles de coins réutilisables.
enum FunetCornerAccentStyle {
  /// Bleu néon — publications Home concernées.
  publicationNeon,

  /// Rouge — Live actuellement en direct.
  liveDirect,

  /// Aucun accent.
  none,
}

extension FunetCornerAccentStyleX on FunetCornerAccentStyle {
  Color? get strokeColor => switch (this) {
        FunetCornerAccentStyle.publicationNeon => FunetBrandAccents.blue,
        FunetCornerAccentStyle.liveDirect => FunetBrandAccents.liveCorner,
        FunetCornerAccentStyle.none => null,
      };

  Color? get glowColor => switch (this) {
        FunetCornerAccentStyle.publicationNeon => FunetBrandAccents.blueGlow,
        FunetCornerAccentStyle.liveDirect => FunetBrandAccents.liveCornerGlow,
        FunetCornerAccentStyle.none => null,
      };
}
