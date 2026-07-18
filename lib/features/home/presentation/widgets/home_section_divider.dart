import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Séparation discrète entre sections Home → Explore.
class HomeSectionDivider extends StatelessWidget {
  const HomeSectionDivider(
      {super.key, this.padding = const EdgeInsets.symmetric(vertical: 14)});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              FunetColors.cyan.withOpacity(0.18),
              Colors.white.withOpacity(0.08),
              FunetColors.cyan.withOpacity(0.18),
              Colors.transparent,
            ],
            stops: const [0, 0.25, 0.5, 0.75, 1],
          ),
        ),
      ),
    );
  }
}
