import 'package:flutter/material.dart';

/// Breakpoints responsive FUNET Premium Design System V1.
abstract final class FunetBreakpoints {
  static const double phoneSmall = 320;
  static const double phone = 390;
  static const double phoneLarge = 430;
  static const double tablet = 600;
  static const double desktop = 900;
  static const double wide = 1200;

  /// Largeur max du feed / lecture confortable.
  static const double feedMaxWidth = 680;
  static const double contentMaxWidth = 720;
  static const double composerMaxWidth = 720;

  static bool isPhone(BuildContext context) =>
      MediaQuery.sizeOf(context).width < tablet;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= tablet && w < desktop;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktop;

  static double pageHorizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < phone) return 12;
    if (w < tablet) return 16;
    if (w < desktop) return 24;
    return 32;
  }

  static double feedHorizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktop) return 16;
    if (w >= tablet) return 12;
    return 8;
  }
}
