import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Immersive fullscreen route with fade + slide transition.
class FunetFullscreenRoute<T> extends PageRouteBuilder<T> {
  FunetFullscreenRoute({required Widget page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: FunetMotion.route,
          reverseTransitionDuration: FunetMotion.medium,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (FunetMotion.reduce(context)) return child;
            final curved = CurvedAnimation(
              parent: animation,
              curve: FunetMotion.standardCurve,
              reverseCurve: FunetMotion.accelerate,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

void openFunetFullscreen(BuildContext context, Widget page) {
  Navigator.of(context).push(FunetFullscreenRoute(page: page));
}
