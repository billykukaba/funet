import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';

/// Dimensions Short Lives Home — vertical immersif (distinct du Live Recommender).
abstract final class HomeShortLiveDims {
  static double railHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 400;
    if (w >= FunetBreakpoints.desktop) return 372;
    if (w >= FunetBreakpoints.tablet) return 348;
    return 320;
  }

  static double cardWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 264;
    if (w >= FunetBreakpoints.desktop) return 248;
    if (w >= FunetBreakpoints.tablet) return 232;
    return 216;
  }

  static double radius(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= FunetBreakpoints.tablet ? 20.0 : 18.0;
  }
}
