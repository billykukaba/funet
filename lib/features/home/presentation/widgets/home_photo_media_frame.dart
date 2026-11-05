import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_visual_scope.dart';

/// Cadre photo Home — DEPTH + micro-bordure galerie (forme inchangée).
///
/// Uniquement pour publications PHOTO / photo fusion.
/// Dimensions = Content Scale ; ici = présentation luxe uniquement.
class HomePhotoMediaFrame extends StatefulWidget {
  const HomePhotoMediaFrame({
    super.key,
    required this.child,
    this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  @override
  State<HomePhotoMediaFrame> createState() => _HomePhotoMediaFrameState();
}

class _HomePhotoMediaFrameState extends State<HomePhotoMediaFrame> {
  var _hovered = false;
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final radius = widget.borderRadius ?? FunetRadius.postBorder;
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);
    final mobile = HomeFunetSignature.mobileGlowFactor(context);

    final visual = HomeVisualScope.maybeOf(context);
    final restNeon = visual.neonIntensity;
    double liftTo(double target) =>
        (restNeon > target ? restNeon : target)
            .clamp(0.0, HomeFunetSignature.glowMoment);
    final intensity = _pressed
        ? liftTo(HomeFunetSignature.glowMoment)
        : (_hovered && !reduce
            ? liftTo(HomeFunetSignature.glowInteractive)
            : restNeon);
    final borderColor =
        HomeFunetSignature.mediaHairline(intensity: intensity, mobileFactor: mobile);
    final lift = (intensity - restNeon).clamp(0.0, 1.0);
    final depthStrength = visual.depthIntensity * (0.98 + 0.10 * lift);
    final dark = FunetAppearance.instance.isDark;
    final corner = radius.topLeft.x;
    final innerRadius = BorderRadius.circular(
      (corner - 0.55).clamp(8.0, corner).toDouble(),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: motion,
          curve: curve,
          decoration: BoxDecoration(
            color: HomePremiumSurfaces.mediaWell,
            borderRadius: radius,
            border: Border.all(color: borderColor, width: 0.55),
            boxShadow: [
              ...HomePremiumSurfaces.mediaDepth(strength: depthStrength),
              ...HomeFunetSignature.glowShadows(
                intensity * visual.accentIntensity * 0.85,
                mobileFactor: mobile,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                widget.child,
                // Micro-reflet haut statique — verre / galerie, pas d’anim.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 1,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(
                              dark ? 0.07 + 0.04 * lift : 0.05 + 0.03 * lift,
                            ),
                            Colors.transparent,
                          ],
                          stops: const [0.08, 0.5, 0.92],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
