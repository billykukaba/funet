import 'package:flutter/material.dart';

/// Durées et courbes centralisées FUNET — micro-interactions premium.
abstract final class FunetMotion {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 280);
  static const Duration panel = Duration(milliseconds: 300);

  /// Ouverture de médias / routes immersives (hors onglets).
  static const Duration route = Duration(milliseconds: 240);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
  static const Curve decelerate = Curves.decelerate;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve emphasizedCurve = emphasized;

  static bool reduce(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  static Duration duration(BuildContext context, Duration preferred) {
    return reduce(context) ? Duration.zero : preferred;
  }

  static Curve curve(BuildContext context, [Curve preferred = standardCurve]) {
    return reduce(context) ? Curves.linear : preferred;
  }
}
