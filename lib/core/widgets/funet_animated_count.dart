import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Compteur discret — fade + léger slide vertical (Module 6).
class FunetAnimatedCount extends StatelessWidget {
  const FunetAnimatedCount({
    super.key,
    required this.value,
    required this.style,
    this.prefix = '',
    this.suffix = '',
  });

  final int value;
  final TextStyle style;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final text = '$prefix$value$suffix';
    if (reduce) {
      return Text(text, style: style, maxLines: 1);
    }
    return AnimatedSwitcher(
      duration: FunetMotion.fast,
      switchInCurve: FunetMotion.enterCurve,
      switchOutCurve: FunetMotion.exitCurve,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey(value),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
  }
}
