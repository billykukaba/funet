import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Overlay double-tap média — cœur / étoile FUNET (Module 6).
class FunetDoubleTapBurst extends StatefulWidget {
  const FunetDoubleTapBurst({
    super.key,
    required this.kind,
    this.onCompleted,
  });

  final FunetCelebrationSignature kind;
  final VoidCallback? onCompleted;

  @override
  State<FunetDoubleTapBurst> createState() => _FunetDoubleTapBurstState();
}

class _FunetDoubleTapBurstState extends State<FunetDoubleTapBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<FunetParticleSpec> _particles;

  @override
  void initState() {
    super.initState();
    final reduce = false;
    _particles = FunetCelebration.particlesFor(
      widget.kind,
      reduce: reduce,
      seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
    );
    _controller = AnimationController(
      vsync: this,
      duration: FunetCelebration.rawDuration(widget.kind),
    )..forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onCompleted?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FunetMotion.reduce(context)) {
      return const SizedBox.shrink();
    }
    const extent = 120.0;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final iconScale = widget.kind == FunetCelebrationSignature.favorite
              ? FunetCelebration.favoriteIconScale(t)
              : FunetCelebration.likeIconScale(t);
          final opacity = t < 0.7 ? 1.0 : (1.0 - ((t - 0.7) / 0.3)).clamp(0.0, 1.0);
          final color = widget.kind == FunetCelebrationSignature.favorite
              ? FunetColors.favoriteGold
              : FunetColorRoles.likeActive;
          final icon = widget.kind == FunetCelebrationSignature.favorite
              ? FunetSymbols.star
              : FunetSymbols.favorite;

          return Opacity(
            opacity: opacity,
            child: SizedBox(
              width: extent,
              height: extent,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FunetCelebrationLayer(
                    progress: ((t - 0.1) / 0.8).clamp(0.0, 1.0),
                    particles: _particles,
                    extent: extent,
                  ),
                  Transform.scale(
                    scale: iconScale * 0.85,
                    child: FunetIcon(
                      icon,
                      filled: true,
                      size: 42,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Host qui affiche un burst centré sur double-tap.
class FunetDoubleTapHost extends StatefulWidget {
  const FunetDoubleTapHost({
    super.key,
    required this.child,
    required this.onDoubleTap,
    this.kind = FunetCelebrationSignature.like,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback onDoubleTap;
  final FunetCelebrationSignature kind;
  final bool enabled;

  @override
  State<FunetDoubleTapHost> createState() => FunetDoubleTapHostState();
}

class FunetDoubleTapHostState extends State<FunetDoubleTapHost> {
  int _burstKey = 0;
  bool _showBurst = false;

  void _handleDoubleTap() {
    if (!widget.enabled) return;
    widget.onDoubleTap();
    if (FunetMotion.reduce(context)) return;
    setState(() {
      _burstKey++;
      _showBurst = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTap: widget.enabled ? _handleDoubleTap : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_showBurst)
            Center(
              child: FunetDoubleTapBurst(
                key: ValueKey(_burstKey),
                kind: widget.kind,
                onCompleted: () {
                  if (mounted) setState(() => _showBurst = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}
