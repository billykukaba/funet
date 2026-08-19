import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Immersive fullscreen route — fade + léger slide (transition majeure).
class FunetFullscreenRoute<T> extends PageRouteBuilder<T> {
  FunetFullscreenRoute({
    required Widget page,
    bool fullscreenDialog = false,
  }) : super(
          fullscreenDialog: fullscreenDialog,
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

/// Fade-only — navigation secondaire / panneaux sans slide.
class FunetFadeRoute<T> extends PageRouteBuilder<T> {
  FunetFadeRoute({required Widget page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: FunetMotion.medium,
          reverseTransitionDuration: FunetMotion.fast,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (FunetMotion.reduce(context)) return child;
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: FunetMotion.standardCurve,
                reverseCurve: FunetMotion.accelerate,
              ),
              child: child,
            );
          },
        );
}

/// Route média / Hero — fond fondu, contenu porté par Hero.
class FunetMediaRoute<T> extends PageRouteBuilder<T> {
  FunetMediaRoute({required Widget page})
      : super(
          opaque: false,
          barrierColor: Colors.black.withOpacity(0.92),
          barrierDismissible: true,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: FunetMotion.route,
          reverseTransitionDuration: FunetMotion.medium,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (FunetMotion.reduce(context)) return child;
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: FunetMotion.standardCurve,
                reverseCurve: FunetMotion.accelerate,
              ),
              child: child,
            );
          },
        );
}

Future<T?> openFunetFullscreen<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(FunetFullscreenRoute<T>(page: page));
}

Future<T?> openFunetFade<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(FunetFadeRoute<T>(page: page));
}

Future<T?> openFunetMedia<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(FunetMediaRoute<T>(page: page));
}

/// Remplace progressivement [MaterialPageRoute] dans les zones pertinentes.
Future<T?> pushFunetPage<T>(
  BuildContext context,
  Widget page, {
  bool fullscreenDialog = false,
}) {
  return Navigator.of(context).push<T>(
    FunetFullscreenRoute<T>(page: page, fullscreenDialog: fullscreenDialog),
  );
}
