import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Langage cinématique du feed Home — entrée unique, quasi invisible.
///
/// Une seule animation au montage (lazy list). Aucun listener scroll.
/// Respecte [FunetMotion.reduce]. Aligné Signature MOTION.
abstract final class HomeCinematicFeed {
  /// Micro translation verticale (px) — Signature : précis, pas théâtral.
  static const double entryOffsetY = 3;

  /// Opacité initiale.
  static const double entryOpacityBegin = 0.0;

  static Duration entryDuration(BuildContext context) =>
      HomeFunetSignature.entryDuration(context);

  static Curve entryCurve(BuildContext context) =>
      HomeFunetSignature.entryCurve(context);
}

/// Apparition douce d’une entrée de feed (publication / section).
///
/// Stable layout : pas de scale, pas de changement de hauteur.
class HomeCinematicEntry extends StatelessWidget {
  const HomeCinematicEntry({
    super.key,
    required this.child,
    this.offsetY = HomeCinematicFeed.entryOffsetY,
  });

  final Widget child;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    if (FunetMotion.reduce(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: HomeCinematicFeed.entryDuration(context),
      curve: HomeCinematicFeed.entryCurve(context),
      builder: (context, t, child) {
        // Opacity uniquement — pas de scale (ratios / scroll stables).
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
