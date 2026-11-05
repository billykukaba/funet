import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Transition de route FUNET — fade + micro-slide, courte et non spectaculaire.
class FunetPageTransitionsBuilder extends PageTransitionsBuilder {
  const FunetPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (FunetMotion.reduce(context)) return child;

    final curved = CurvedAnimation(
      parent: animation,
      curve: FunetMotion.softSnap,
      reverseCurve: FunetMotion.accelerate,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Thème de transitions de pages partagé (toutes plateformes).
const funetPageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: FunetPageTransitionsBuilder(),
    TargetPlatform.iOS: FunetPageTransitionsBuilder(),
    TargetPlatform.windows: FunetPageTransitionsBuilder(),
    TargetPlatform.macOS: FunetPageTransitionsBuilder(),
    TargetPlatform.linux: FunetPageTransitionsBuilder(),
    TargetPlatform.fuchsia: FunetPageTransitionsBuilder(),
  },
);
