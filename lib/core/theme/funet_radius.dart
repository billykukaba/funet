import 'package:flutter/material.dart';

/// Rayons de coins uniformes FUNET Premium Design System V1.
///
/// [FunetRadii] = tokens officiels du thème unique.
/// [FunetRadius] = API historique conservée pour l’UI existante.
abstract final class FunetRadii {
  FunetRadii._();

  static const double xs = 6.0;
  static const double small = 10.0;
  static const double buttonSmall = 12.0;
  static const double button = 14.0;
  static const double input = 14.0;
  static const double chip = 14.0;
  static const double card = 18.0;
  static const double media = 18.0;
  static const double dialog = 20.0;
  static const double menu = 16.0;
  static const double large = 24.0;
  static const double pill = 999.0;
}

abstract final class FunetRadius {
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double capsule = FunetRadii.pill;

  /// Alias sémantiques mission.
  static const double radiusSmall = xs;
  static const double radiusMedium = s;
  static const double radiusLarge = m;
  static const double radiusXLarge = xl;
  static const double radiusPill = capsule;
  static const double radiusCircle = capsule;

  /// Publications (photos, vidéos, Fuwrite, Discovert…).
  /// Géométrie publications non modifiée dans cette étape thème.
  static double post(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 800 ? 20 : 18;
  }

  static const double image = FunetRadii.media;
  static const double search = 20;
  static const double card = FunetRadii.card;
  static const double button = FunetRadii.pill;
  static const double input = FunetRadii.input;
  static const double sheet = FunetRadii.large;

  static BorderRadius circular(double r) => BorderRadius.circular(r);

  static BorderRadius get postBorder => BorderRadius.circular(image);
  static BorderRadius get searchBorder => BorderRadius.circular(search);
  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get buttonBorder => BorderRadius.circular(button);
  static BorderRadius get inputBorder => BorderRadius.circular(input);
  static BorderRadius get sheetTop =>
      const BorderRadius.vertical(top: Radius.circular(sheet));
}
