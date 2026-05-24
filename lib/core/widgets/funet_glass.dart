import 'dart:ui';

import 'package:flutter/material.dart';

/// Optional soft glass layer — no borders or cyan framing.
class FunetGlass extends StatelessWidget {
  const FunetGlass({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.blur = 12,
    this.opacity = 0.04,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: Colors.white.withOpacity(opacity),
          ),
          child: child,
        ),
      ),
    );
  }
}
