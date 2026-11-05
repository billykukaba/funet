import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Voile d’ambiance Home — DEPTH niveau 1, contenu prioritaire.
///
/// Transparent au centre pour laisser passer le fond [FunetBackgroundLayer].
/// Jamais un moteur d’effets par publication (Visual Intelligence reste locale).
class HomeAmbientVeil extends StatelessWidget {
  const HomeAmbientVeil({
    super.key,
    this.intensity = 0.48,
  });

  /// 0–1 — multiplie le voile (jamais un changement de thème).
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final t = intensity.clamp(0.35, 0.65);
    final mobile = HomeFunetSignature.mobileGlowFactor(context);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.3,
                colors: [
                  Colors.transparent,
                  FunetAppearance.instance.isDark
                      ? Colors.black.withOpacity(0.09 + 0.035 * t)
                      : const Color(0xFF3A362E).withOpacity(0.035 + 0.012 * t),
                ],
                stops: const [0.62, 1.0],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -1.1),
                radius: 1.05,
                colors: [
                  FunetColorRoles.activeIndicator.withOpacity(
                    (FunetAppearance.instance.isDark
                            ? 0.010 + 0.006 * t
                            : 0.006 + 0.003 * t) *
                        mobile,
                  ),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.58],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
