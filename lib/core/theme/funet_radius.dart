import 'package:flutter/material.dart';

/// Rayons de coins uniformes FUNET.
abstract final class FunetRadius {
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 20;
  static const double xl = 24;
  static const double capsule = 999;

  /// Publications (photos, vidéos, Fuwrite, Discovert…).
  static double post(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 800 ? 20 : 18;
  }

  /// Images rectangulaires génériques (miniatures, couvertures).
  static const double image = 18;

  /// Barres de recherche, chips.
  static const double search = 20;

  /// Cartes flottantes / glass.
  static const double card = 20;

  /// Boutons.
  static const double button = 999;

  static BorderRadius circular(double r) => BorderRadius.circular(r);

  static BorderRadius get postBorder => BorderRadius.circular(image);

  static BorderRadius get searchBorder => BorderRadius.circular(search);

  static BorderRadius get cardBorder => BorderRadius.circular(card);

  static BorderRadius get buttonBorder => BorderRadius.circular(button);
}
