import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';

/// Dimensions des **Lives recommandés** — signature Home (plus immersives que v1).
///
/// Distinctes de [HomeLiveRecoDims] (Short Live / Flow Video).
abstract final class RecommendedLiveDims {
  static double railHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 276;
    if (w >= FunetBreakpoints.desktop) return 256;
    if (w >= FunetBreakpoints.tablet) return 240;
    return 228;
  }

  static double cardWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 380;
    if (w >= FunetBreakpoints.desktop) return 352;
    if (w >= FunetBreakpoints.tablet) return 328;
    return 312;
  }
}
