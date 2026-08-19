import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/interactions/home_publication_pulse_bus.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_animated_count.dart';

class LikeReactionButton extends StatefulWidget {
  const LikeReactionButton({
    super.key,
    required this.size,
    this.label,
    this.compact = false,
    this.onLiked,
    this.onHoldLikers,
    this.inactiveColor,
    this.contentId,
    this.userId = 'local-user',
    this.baseCount,
    this.showAnimatedCount = false,
  });

  final double size;
  final String? label;
  final bool compact;
  final VoidCallback? onLiked;
  final VoidCallback? onHoldLikers;
  final Color? inactiveColor;
  final String? contentId;
  final String userId;
  final int? baseCount;
  final bool showAnimatedCount;

  @override
  State<LikeReactionButton> createState() => _LikeReactionButtonState();
}

class _LikeReactionButtonState extends State<LikeReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final VoidCallback _pulseHandler;
  Timer? _holdTimer;
  Timer? _holdPreviewTimer;
  bool _liked = false;
  bool _holdTriggered = false;
  bool _holdPreview = false;
  bool _celebrate = false;
  bool _pressed = false;
  bool _hovered = false;
  int _delta = 0;
  List<FunetParticleSpec> _particles = const [];

  int get _displayCount {
    final base = widget.baseCount ?? _parseCount(widget.label) ?? 0;
    return (base + _delta).clamp(0, 1 << 30);
  }

  static int? _parseCount(String? label) {
    if (label == null) return null;
    final cleaned = label.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  @override
  void initState() {
    super.initState();
    _pulseHandler = triggerLikeFromMedia;
    _controller = AnimationController(
      vsync: this,
      duration: FunetCelebration.like,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _celebrate = false;
          _particles = const [];
        });
      }
    });
    final contentId = widget.contentId;
    if (contentId != null) {
      _liked =
          LocalIntegrityRepository.instance.isLikedBy(widget.userId, contentId);
      HomePublicationPulseBus.registerLike(contentId, _pulseHandler);
    }
  }

  @override
  void didUpdateWidget(covariant LikeReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentId != widget.contentId) {
      if (oldWidget.contentId != null) {
        HomePublicationPulseBus.unregisterLike(
          oldWidget.contentId!,
          _pulseHandler,
        );
      }
      if (widget.contentId != null) {
        HomePublicationPulseBus.registerLike(widget.contentId!, _pulseHandler);
      }
    }
  }

  @override
  void dispose() {
    if (widget.contentId != null) {
      HomePublicationPulseBus.unregisterLike(widget.contentId!, _pulseHandler);
    }
    _holdTimer?.cancel();
    _holdPreviewTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _holdTriggered = false;
    _holdPreview = false;
    setState(() => _pressed = true);
    _holdTimer?.cancel();
    _holdPreviewTimer?.cancel();
    if (widget.onHoldLikers == null) return;
    _holdPreviewTimer = Timer(const Duration(milliseconds: 280), () {
      if (!mounted || _holdTriggered) return;
      setState(() => _holdPreview = true);
    });
    _holdTimer = Timer(const Duration(milliseconds: 800), () {
      _holdTriggered = true;
      if (mounted) setState(() => _holdPreview = false);
      widget.onHoldLikers?.call();
    });
  }

  void _onTapEnd() {
    setState(() {
      _pressed = false;
      _holdPreview = false;
    });
    _holdTimer?.cancel();
    _holdPreviewTimer?.cancel();
    if (!_holdTriggered) {
      _toggleLike();
    }
  }

  Future<void> _toggleLike() async {
    final contentId = widget.contentId;
    final wasLiked = _liked;
    if (contentId != null) {
      final nextLiked = !_liked;
      final result = await LocalIntegrityRepository.instance.intendLike(
        userId: widget.userId,
        contentId: contentId,
        like: nextLiked,
      );
      if (!mounted) return;
      if (!result.accepted) {
        setState(() {
          _liked = LocalIntegrityRepository.instance
              .isLikedBy(widget.userId, contentId);
          _delta = 0;
        });
        _playFeedback(celebrate: _liked && !wasLiked);
        return;
      }
      setState(() {
        _liked = LocalIntegrityRepository.instance
            .isLikedBy(widget.userId, contentId);
        if (_liked != wasLiked) {
          _delta += _liked ? 1 : -1;
        }
      });
    } else {
      setState(() {
        _liked = !_liked;
        _delta += _liked ? 1 : -1;
      });
    }
    if (!FunetMotion.reduce(context)) {
      HapticFeedback.selectionClick();
    }
    _playFeedback(celebrate: _liked && !wasLiked);
    widget.onLiked?.call();
  }

  void _playFeedback({required bool celebrate}) {
    if (!mounted) return;
    final reduce = FunetMotion.reduce(context);
    _controller.duration = FunetCelebration.durationFor(
      context,
      FunetCelebrationSignature.like,
    );
    if (reduce || !celebrate) {
      setState(() {
        _celebrate = false;
        _particles = const [];
      });
      _controller.value = 1;
      return;
    }
    setState(() {
      _celebrate = true;
      _particles = FunetCelebration.particlesFor(
        FunetCelebrationSignature.like,
        reduce: false,
        seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
      );
    });
    _controller.forward(from: 0);
  }

  void triggerLikeFromMedia() {
    if (_liked) {
      _playFeedback(celebrate: true);
      return;
    }
    _toggleLike();
  }

  @override
  Widget build(BuildContext context) {
    final burstExtent = widget.size * 2.6;
    final reduce = FunetMotion.reduce(context);
    final pressScale = reduce
        ? 1.0
        : (_pressed
            ? FunetMotion.microPressScale
            : (_hovered ? FunetMotion.hoverScale : 1.0));
    final showCount = widget.showAnimatedCount ||
        (!widget.compact && widget.label != null);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTapDown: widget.onHoldLikers != null
            ? _onTapDown
            : (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          if (widget.onHoldLikers != null) {
            _onTapEnd();
          } else {
            setState(() => _pressed = false);
            _toggleLike();
          }
        },
        onTapCancel: () {
          _holdTimer?.cancel();
          _holdPreviewTimer?.cancel();
          setState(() {
            _pressed = false;
            _holdPreview = false;
          });
        },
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
                          ? FunetCelebration.likeIconScale(t)
                          : (_holdPreview && !reduceMotion ? 1.08 : 1.0);

                      final heartColor = _liked
                          ? FunetColorRoles.likeActive
                          : (widget.inactiveColor ??
                              FunetColorRoles.reactionIcon);

                      final particleT = _celebrate && !reduceMotion
                          ? ((t - 0.18) / 0.72).clamp(0.0, 1.0)
                          : 0.0;

                      return Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          if (_holdPreview && !reduceMotion)
                            Container(
                              width: widget.size * 0.92,
                              height: widget.size * 0.92,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: FunetColorRoles.likeActive
                                      .withOpacity(0.45),
                                  width: 1.4,
                                ),
                              ),
                            ),
                          if (particleT > 0)
                            FunetCelebrationLayer(
                              progress: particleT,
                              particles: _particles,
                              extent: burstExtent,
                            ),
                          Transform.scale(
                            scale: scale,
                            child: FunetIcon(
                              FunetSymbols.favorite,
                              filled: _liked,
                              size: widget.size * 0.52,
                              color: heartColor,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              if (showCount) ...[
                const SizedBox(height: 3),
                FunetAnimatedCount(
                  value: _displayCount,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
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
