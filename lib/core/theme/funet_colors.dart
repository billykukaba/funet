import 'package:flutter/material.dart';

/// FUNET official design tokens — logo blue, black, white.
abstract final class FunetColors {
  /// Logo blue — primary brand color.
  static const logoBlue = Color(0xFF00A3FF);

  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);

  static const background = black;
  static const surface = Color(0xFF0A0A0A);

  /// Legacy aliases — map to logo blue for minimal churn across the app.
  static const gold = logoBlue;
  static const goldSoft = Color(0xFF33B5FF);
  static const goldGlow = Color(0x6600A3FF);

  static const cyan = logoBlue;
  static const accent = logoBlue;
}
