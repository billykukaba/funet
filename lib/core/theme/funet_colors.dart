import 'package:flutter/material.dart';

/// FUNET luxury design tokens — black, white, gold.
abstract final class FunetColors {
  static const background = Color(0xFF050505);
  static const surface = Color(0xFF0C0C0E);
  static const white = Color(0xFFFFFFFF);
  static const gold = Color(0xFFD4AF37);
  static const goldSoft = Color(0xFFE8C872);
  static const goldGlow = Color(0x66D4AF37);

  /// Primary accent — gold (legacy name kept for minimal churn).
  static const cyan = gold;
  static const accent = gold;
}
