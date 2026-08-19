import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/interactions/home_publication_pulse_bus.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Discovert-only favorite star — signature or + étincelles (Module 6).
class FavoriteReactionButton extends StatefulWidget {
  const FavoriteReactionButton({
    super.key,
    required this.size,
    this.label,
    this.compact = false,
    this.onFavorited,
    this.publicationId,
  });

  final double size;
  final String? label;
  final bool compact;
  final VoidCallback? onFavorited;
  final String? publicationId;

  @override
  State<FavoriteReactionButton> createState() => _FavoriteReactionButtonState();
}

class _FavoriteReactionButtonState extends State<FavoriteReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final VoidCallback _pulseHandler;
  bool _favorited = false;
  bool _celebrate = false;
  bool _pressed = false;
  bool _hovered = false;
  List<FunetParticleSpec> _particles = const [];

  static const _activeYellow = FunetColors.favoriteGold;

  bool get _resolvedFavorited {
    final id = widget.publicationId;
    if (id != null) return DiscovertFavoritesStore.isSaved(id);
    return _favorited;
  }

  @override
  void initState() {
    super.initState();
    _pulseHandler = _onTap;
    _favorited = _resolvedFavorited;
    DiscovertFavoritesStore.instance.addListener(_onStoreChanged);
    final id = widget.publicationId;
    if (id != null) {
      HomePublicationPulseBus.registerFavorite(id, _pulseHandler);
    }
    _controller = AnimationController(
      vsync: this,
      duration: FunetCelebration.favorite,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _celebrate = false;
          _particles = const [];
        });
      }
    });
  }

  void _onStoreChanged() {
    if (!mounted) return;
    final next = _resolvedFavorited;
    if (next != _favorited) {
      setState(() => _favorited = next);
    }
  }

  @override
  void didUpdateWidget(covariant FavoriteReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.publicationId != widget.publicationId) {
      if (oldWidget.publicationId != null) {
        HomePublicationPulseBus.unregisterFavorite(
          oldWidget.publicationId!,
          _pulseHandler,
        );
      }
      if (widget.publicationId != null) {
        HomePublicationPulseBus.registerFavorite(
          widget.publicationId!,
          _pulseHandler,
        );
      }
      _favorited = _resolvedFavorited;
    }
  }

  @override
  void dispose() {
    if (widget.publicationId != null) {
      HomePublicationPulseBus.unregisterFavorite(
        widget.publicationId!,
        _pulseHandler,
      );
    }
    DiscovertFavoritesStore.instance.removeListener(_onStoreChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    final was = _resolvedFavorited;
    if (widget.onFavorited != null) {
      widget.onFavorited!();
    } else {
      setState(() => _favorited = !was);
    }
    final now = widget.publicationId != null
        ? DiscovertFavoritesStore.isSaved(widget.publicationId!)
        : !was;
    setState(() => _favorited = now);

    final celebrate = now && !was;
    final reduce = FunetMotion.reduce(context);
    if (!reduce) {
      HapticFeedback.selectionClick();
    }
    _controller.duration = FunetCelebration.durationFor(
      context,
      FunetCelebrationSignature.favorite,
    );
    if (reduce || !celebrate) {
      setState(() {
        _celebrate = false;
        _particles = const [];
      });
      _controller.value = 1;
      if (!reduce && was && !now) {
        _controller.duration = FunetMotion.fast;
        _controller.forward(from: 0.55);
      }
      return;
    }
    setState(() {
      _celebrate = true;
      _particles = FunetCelebration.particlesFor(
        FunetCelebrationSignature.favorite,
        reduce: false,
        seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
      );
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final burstExtent = widget.size * 2.4;
    final reduce = FunetMotion.reduce(context);
    final pressScale = reduce
        ? 1.0
        : (_pressed
            ? FunetMotion.microPressScale
            : (_hovered ? FunetMotion.hoverScale : 1.0));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _onTap,
        child: AnimatedScale(
          scale: pressScale,
          duration: FunetMotion.duration(context, FunetMotion.fast),
          curve: FunetMotion.curve(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: widget.size,
                height: widget.size,
                child: OverflowBox(
                  minWidth: burstExtent,
                  maxWidth: burstExtent,
                  minHeight: burstExtent,
                  maxHeight: burstExtent,
                  alignment: Alignment.center,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final t = _controller.value;
                      final reduceMotion = FunetMotion.reduce(context);
                      final scale = (!reduceMotion && _celebrate)
                          ? FunetCelebration.favoriteIconScale(t)
                          : 1.0;
                      final lift = (!reduceMotion && _celebrate)
                          ? -3.0 *
                              (1.0 -
                                  ((t - 0.35) / 0.65).clamp(0.0, 1.0)) *
                              Curves.easeOut.transform(
                                (t / 0.35).clamp(0.0, 1.0),
                              )
                          : 0.0;
                      final particleT = _celebrate && !reduceMotion
                          ? ((t - 0.12) / 0.78).clamp(0.0, 1.0)
                          : 0.0;
                      final color =
                          _favorited ? _activeYellow : FunetColors.white;

                      return Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          if (particleT > 0)
                            FunetCelebrationLayer(
                              progress: particleT,
                              particles: _particles,
                              extent: burstExtent,
                            ),
                          Transform.translate(
                            offset: Offset(0, lift),
                            child: Transform.scale(
                              scale: scale,
                              child: AnimatedSwitcher(
                                duration: FunetMotion.duration(
                                  context,
                                  FunetMotion.fast,
                                ),
                                switchInCurve: FunetMotion.enterCurve,
                                switchOutCurve: FunetMotion.exitCurve,
                                transitionBuilder: (child, anim) {
                                  return FadeTransition(
                                    opacity: anim,
                                    child: ScaleTransition(
                                      scale: Tween<double>(begin: 0.86, end: 1)
                                          .animate(anim),
                                      child: child,
                                    ),
                                  );
                                },
                                child: FunetIcon(
                                  key: ValueKey(_favorited),
                                  FunetSymbols.star,
                                  filled: _favorited,
                                  size: widget.size * 0.52,
                                  color: color,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (!widget.compact && widget.label != null) ...[
                const SizedBox(height: 3),
                Text(
                  widget.label!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.72),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
