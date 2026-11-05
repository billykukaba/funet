import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/abonner/abonner_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// FUNET Magnetic Subscribe — S’abonner uniquement.
///
/// [following] / [onPressed] restent la source de vérité (pas de fake success).
class AbonnerMagneticSubscribe extends StatefulWidget {
  const AbonnerMagneticSubscribe({
    super.key,
    required this.following,
    required this.onPressed,
    this.enabled = true,
  });

  final bool following;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  State<AbonnerMagneticSubscribe> createState() =>
      _AbonnerMagneticSubscribeState();
}

class _AbonnerMagneticSubscribeState extends State<AbonnerMagneticSubscribe>
    with TickerProviderStateMixin {
  var _hovered = false;
  var _busy = false;

  /// Reflet one-shot au press.
  late final AnimationController _sweep;
  /// Anneau de validation one-shot quand following passe à true.
  late final AnimationController _ring;

  @override
  void initState() {
    super.initState();
    _sweep = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _ring = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant AbonnerMagneticSubscribe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.following && widget.following) {
      _busy = false;
      if (!FunetMotion.reduce(context)) {
        _ring.forward(from: 0);
      }
    }
    if (oldWidget.following && !widget.following) {
      _busy = false;
      _ring.value = 0;
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _ring.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (!widget.enabled || widget.onPressed == null || _busy) return;
    final wasFollowing = widget.following;
    if (!wasFollowing) {
      setState(() => _busy = true);
    }
    if (!FunetMotion.reduce(context)) {
      _sweep.forward(from: 0);
    }
    widget.onPressed!();
    // Verrou court uniquement à l’abonnement (évite double tap).
    if (!wasFollowing) {
      await Future<void>.delayed(const Duration(milliseconds: 520));
      if (mounted && _busy && !widget.following) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);
    final following = widget.following;
    final label = following ? 'Abonné' : "S'abonner";
    final semantics = following
        ? 'Abonné à cet utilisateur'
        : "S'abonner à cet utilisateur";
    final fill = following
        ? AbonnerPremiumSurfaces.magneticFillFollowing
        : (_hovered
            ? AbonnerPremiumSurfaces.magneticFillHover
            : AbonnerPremiumSurfaces.magneticFill);
    final border = _hovered && !following
        ? AbonnerPremiumSurfaces.magneticBorderHover
        : AbonnerPremiumSurfaces.magneticBorder;

    return Semantics(
      button: true,
      enabled: widget.enabled && widget.onPressed != null,
      label: semantics,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FunetPressable(
          onTap: _handleTap,
          enabled: widget.enabled && widget.onPressed != null && !_busy,
          scale: FunetMotion.pressScale,
          borderRadius: BorderRadius.circular(
            AbonnerPremiumSurfaces.magneticRadius,
          ),
          child: AnimatedBuilder(
            animation: Listenable.merge([_sweep, _ring]),
            builder: (context, _) {
              final ringT = Curves.easeOut.transform(_ring.value);
              final sweepT = Curves.easeInOut.transform(_sweep.value);

                return Transform.translate(
                  offset: Offset(
                    0,
                    _hovered && !following && !reduce ? -0.6 : 0,
                  ),
                  child: CustomPaint(
                    foregroundPainter: _ring.value > 0 && _ring.value < 1
                        ? _MagneticRingPainter(
                            progress: ringT,
                            color: FunetColorRoles.activeIndicator,
                          )
                        : null,
                    child: AnimatedContainer(
                      duration: reduce ? Duration.zero : motion,
                      curve: curve,
                      height: AbonnerPremiumSurfaces.magneticHeight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AbonnerPremiumSurfaces.magneticPadH,
                      ),
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: BorderRadius.circular(
                          AbonnerPremiumSurfaces.magneticRadius,
                        ),
                        border: Border.all(color: border, width: 0.7),
                        boxShadow: [
                          ...AbonnerPremiumSurfaces.chromeDepth(
                            strength: _hovered ? 0.7 : 0.45,
                          ),
                          if (_hovered && !following)
                            ...HomeFunetSignature.glowShadows(0.14),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (sweepT > 0 && sweepT < 1 && !reduce)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: (1 - (sweepT - 0.5).abs() * 2)
                                      .clamp(0.0, 0.35),
                                  child: Align(
                                    alignment: Alignment(
                                      -1.2 + 2.4 * sweepT,
                                      0,
                                    ),
                                    child: Container(
                                      width: 22,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.transparent,
                                            FunetColorRoles.activeIndicator
                                                .withOpacity(0.28),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          AnimatedSwitcher(
                            duration: reduce ? Duration.zero : motion,
                            switchInCurve: curve,
                            switchOutCurve: FunetMotion.accelerate,
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(begin: 0.94, end: 1)
                                      .animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: Row(
                              key: ValueKey(following),
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (following) ...[
                                  Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: FunetColorRoles.activeIndicator
                                        .withOpacity(0.92),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: following
                                        ? AbonnerPremiumSurfaces
                                            .magneticLabelFollowing
                                        : AbonnerPremiumSurfaces
                                            .magneticLabel,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                    letterSpacing: 0.15,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
            },
          ),
        ),
      ),
    );
  }
}

class _MagneticRingPainter extends CustomPainter {
  _MagneticRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1 - progress) * 0.55;
    if (opacity <= 0.01) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(AbonnerPremiumSurfaces.magneticRadius),
    );
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _MagneticRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
