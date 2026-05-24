import 'package:flutter/material.dart';

/// Immersive fullscreen route with fade + slide transition.
class FunetFullscreenRoute<T> extends PageRouteBuilder<T> {
  FunetFullscreenRoute({required Widget page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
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
