import 'package:flutter/material.dart';

/// Rayons de coins uniformes FUNET Premium Design System V1.
abstract final class FunetRadius {
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double capsule = 999;

  /// Alias sémantiques mission.
  static const double radiusSmall = xs;
  static const double radiusMedium = s;
  static const double radiusLarge = m;
  static const double radiusXLarge = xl;
  static const double radiusPill = capsule;
  static const double radiusCircle = capsule;

  /// Publications (photos, vidéos, Fuwrite, Discovert…).
  static double post(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 800 ? 20 : 18;
  }

  static const double image = 18;
  static const double search = 20;
  static const double card = 20;
  static const double button = 999;
  static const double input = 14;
  static const double sheet = 24;

  static BorderRadius circular(double r) => BorderRadius.circular(r);

  static BorderRadius get postBorder => BorderRadius.circular(image);
  static BorderRadius get searchBorder => BorderRadius.circular(search);
  static BorderRadius get cardBorder => BorderRadius.circular(card);
  static BorderRadius get buttonBorder => BorderRadius.circular(button);
  static BorderRadius get inputBorder => BorderRadius.circular(input);
  static BorderRadius get sheetTop =>
      const BorderRadius.vertical(top: Radius.circular(sheet));
}
