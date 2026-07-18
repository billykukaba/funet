import 'package:flutter/material.dart';

/// Espacements uniformes FUNET.
abstract final class FunetSpacing {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets pagePadding = EdgeInsets.all(l);
  static const EdgeInsets pagePaddingH = EdgeInsets.symmetric(horizontal: l);
  static const EdgeInsets cardPadding = EdgeInsets.all(m);
}
