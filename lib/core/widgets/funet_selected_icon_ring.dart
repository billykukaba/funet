import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Cercle bleu discret autour de l’icône de navigation active.
///
/// Pas de halo, pas d’ombre bleue, bordure fine + fond très transparent.
class FunetSelectedIconRing extends StatelessWidget {
  const FunetSelectedIconRing({
    super.key,
    required this.child,
    this.size = 44,
    this.borderWidth = 1.6,
  });

  final Widget child;
  final double size;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.standard);
    final reduce = FunetMotion.reduce(context);

    return Semantics(
      selected: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduce ? 1 : 0.96, end: 1),
        duration: duration,
        curve: FunetMotion.curve(context),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale > 1.04 ? 1.04 : scale,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: duration,
          curve: FunetMotion.curve(context),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: FunetColorRoles.activeNavFill,
            border: Border.all(
              color: FunetColorRoles.activeNavBorder,
              width: borderWidth,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
