import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_glass_tokens.dart';
import 'package:funet/core/theme/funet_shadows.dart';

/// Carte glass FUNET — même famille visuelle que [FunetGlass] / nav.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = FunetGlassTokens.radiusCard;
    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Colors.white.withOpacity(FunetGlassTokens.fillOpacitySoft),
        border: Border.all(color: FunetGlassTokens.border),
        boxShadow: FunetShadows.card,
      ),
      child: child,
    );

    // Web : pas de BackdropFilter (coût GPU) — surface opaque légère.
    if (kIsWeb) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: surface,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: FunetGlassTokens.blurSoft,
          sigmaY: FunetGlassTokens.blurSoft,
        ),
        child: surface,
      ),
    );
  }
}
