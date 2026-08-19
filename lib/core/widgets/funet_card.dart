import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_glass_tokens.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Carte FUNET avec surface premium discrète.
class FunetCard extends StatelessWidget {
  const FunetCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.onTap,
    this.pressable = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool pressable;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? FunetRadius.postBorder;
    Widget content = Container(
      padding: padding ?? FunetSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: FunetSurfaces.pearlFill,
        boxShadow: FunetShadows.card,
        border: Border.all(color: FunetSurfaces.pearlBorder),
      ),
      child: child,
    );

    if (pressable || onTap != null) {
      content = FunetPressable(
        onTap: onTap,
        scale: FunetMotion.pressScale,
        borderRadius: radius,
        child: content,
      );
    }
    return content;
  }
}

/// Effet verre léger pour éléments flottants — tokens [FunetGlassTokens].
class FunetGlassSurface extends StatelessWidget {
  const FunetGlassSurface({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.blur,
    this.enableBlur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double? blur;
  final bool enableBlur;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? FunetGlassTokens.cardBorderRadius;
    final sigma = blur ?? FunetGlassTokens.blurSoft;
    final useBlur = enableBlur && !kIsWeb;

    Widget surface = Container(
      padding: padding ?? FunetSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: FunetSurfaces.pearlFill,
        border: Border.all(color: FunetGlassTokens.border),
        boxShadow: FunetShadows.floating,
      ),
      child: child,
    );

    if (!useBlur) return ClipRRect(borderRadius: radius, child: surface);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: surface,
      ),
    );
  }
}
