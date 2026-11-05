import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';

/// Contour média Home — micro-bordure + profondeur douce (forme inchangée).
///
/// Glow Signature : Rest → Active, jamais gaming. Mobile amorti.
class HomePublicationNeonFrame extends StatelessWidget {
  const HomePublicationNeonFrame({
    super.key,
    required this.child,
    this.borderRadius,
    this.intensity = HomePremiumSurfaces.neonRest,
    this.withDepth = true,
    this.depthStrength = 1.0,
  });

  final Widget child;
  final BorderRadius? borderRadius;

  /// 0–1 : intensité du néon (garder bas pour le premium discret).
  final double intensity;

  /// Ombre galerie — désactiver si le parent gère déjà la profondeur.
  final bool withDepth;

  /// Multiplicateur profondeur ([HomeVisualTokens.depthIntensity]).
  final double depthStrength;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? FunetRadius.postBorder;
    final mobile = HomeFunetSignature.mobileGlowFactor(context);
    final t = intensity.clamp(0.0, HomeFunetSignature.glowMoment);
    final borderColor =
        HomeFunetSignature.mediaHairline(intensity: t, mobileFactor: mobile);
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);

    return AnimatedContainer(
      duration: motion,
      curve: curve,
      decoration: BoxDecoration(
        color: HomePremiumSurfaces.mediaWell,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: 0.55),
        boxShadow: [
          if (withDepth)
            ...HomeFunetSignature.depthMedia(
              strength: depthStrength * (0.92 + 0.12 * t),
            ),
          ...HomeFunetSignature.glowShadows(t, mobileFactor: mobile),
        ],
      ),
      clipBehavior: radius == BorderRadius.zero ? Clip.none : Clip.antiAlias,
      child: child,
    );
  }
}
