import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';
import 'package:funet/core/widgets/favorite_reaction_button.dart';
import 'package:funet/core/widgets/funet_comment_icon.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Bouton de réaction FUNET — cercle transparent + icône prioritaire.
///
/// Utilisé par [HomeReactionCluster] (Home + Flow). Logique métier inchangée.
class FunetReactionButton extends StatefulWidget {
  const FunetReactionButton({
    super.key,
    required this.action,
    required this.size,
    this.compact = true,
    this.iconColor,
    this.showCount = true,
  });

  final ReactionAction action;
  final double size;
  final bool compact;
  final Color? iconColor;
  final bool showCount;

  @override
  State<FunetReactionButton> createState() => _FunetReactionButtonState();
}

class _FunetReactionButtonState extends State<FunetReactionButton>
    with SingleTickerProviderStateMixin {
  var _pressed = false;
  var _hovered = false;
  late final AnimationController _burst;
  List<FunetParticleSpec> _particles = const [];
  FunetCelebrationSignature? _softSignature;

  bool get _displayCount {
    if (!widget.showCount || widget.action.kind == ReactionKind.more) {
      return false;
    }
    return widget.action.label.trim().isNotEmpty;
  }

  /// Réserve la hauteur du compteur pour aligner ⋮ avec Like/Comment/Share.
  bool get _reserveCountSlot {
    if (!widget.showCount) return false;
    if (widget.action.kind == ReactionKind.more) return true;
    return _displayCount;
  }

  Color get _borderColor {
    if (_pressed || _hovered) {
      return FunetColorRoles.reactionCircleBorderEmphasis;
    }
    return FunetColorRoles.reactionCircleBorder;
  }

  @override
  void initState() {
    super.initState();
    _burst = AnimationController(
      vsync: this,
      duration: FunetCelebration.soft,
    );
    _burst.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _particles = const [];
          _softSignature = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _playSoftBurst(FunetCelebrationSignature signature) {
    if (!mounted) return;
    final reduce = FunetMotion.reduce(context);
    _burst.duration = FunetCelebration.durationFor(context, signature);
    if (reduce) {
      setState(() {
        _particles = const [];
        _softSignature = null;
      });
      _burst.value = 1;
      return;
    }
    setState(() {
      _softSignature = signature;
      _particles = FunetCelebration.particlesFor(
        signature,
        reduce: false,
        seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
      );
    });
    _burst.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.press);
    final curve = FunetMotion.curve(context);
    final color = widget.iconColor ?? FunetColorRoles.reactionIcon;
    final visualSize = widget.size;
    // Zone tactile confortable même si le cercle visuel est fin.
    final hit = math.max(visualSize, 44.0);
    final burstExtent = visualSize * 2.3;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => setState(() => _pressed = true),
            onPointerUp: (_) => setState(() => _pressed = false),
            onPointerCancel: (_) => setState(() => _pressed = false),
            child: SizedBox(
              width: hit,
              height: hit,
              child: Center(
                child: AnimatedScale(
                  scale: FunetMotion.reduce(context)
                      ? 1.0
                      : (_pressed
                          ? FunetMotion.microPressScale
                          : (_hovered ? FunetMotion.hoverScale : 1.0)),
                  duration: duration,
                  curve: curve,
                  child: SizedBox(
                    width: visualSize,
                    height: visualSize,
                    child: OverflowBox(
                      minWidth: burstExtent,
                      maxWidth: burstExtent,
                      minHeight: burstExtent,
                      maxHeight: burstExtent,
                      alignment: Alignment.center,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedBuilder(
                            animation: _burst,
                            builder: (context, _) {
                              if (_particles.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return FunetCelebrationLayer(
                                progress: _burst.value,
                                particles: _particles,
                                extent: burstExtent,
                              );
                            },
                          ),
                          AnimatedContainer(
                            duration: duration,
                            curve: curve,
                            width: visualSize,
                            height: visualSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: FunetColorRoles.reactionCircleFill,
                              border: Border.all(
                                color: _borderColor,
                                width: FunetReactionChrome.strokeWidth,
                              ),
                            ),
                            alignment: Alignment.center,
                            clipBehavior: Clip.none,
                            child: _buildInner(color, visualSize),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_displayCount) ...[
          const SizedBox(height: 3),
          SizedBox(
            width: math.max(visualSize, 40),
            child: Text(
              widget.action.label.trim(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.1,
                letterSpacing: 0.1,
                color: color.withOpacity(0.78),
              ),
            ),
          ),
        ] else if (_reserveCountSlot) ...[
          const SizedBox(height: 3),
          const SizedBox(height: 11),
        ],
      ],
    );
  }

  Widget _buildInner(Color color, double size) {
    final action = widget.action;

    if (action.kind == ReactionKind.like) {
      return LikeReactionButton(
        size: size * FunetReactionChrome.likeInnerRatio,
        label: null,
        compact: true,
        inactiveColor: color,
        onLiked: action.onTap,
        onHoldLikers: action.onLongPress,
      );
    }
    if (action.kind == ReactionKind.favorite) {
      return FavoriteReactionButton(
        size: size * FunetReactionChrome.favoriteInnerRatio,
        label: null,
        compact: true,
        onFavorited: action.onTap,
      );
    }

    final iconSize = size * FunetReactionChrome.iconRatio;
    final softSig = switch (action.kind) {
      ReactionKind.comment => FunetCelebrationSignature.comment,
      ReactionKind.share => FunetCelebrationSignature.share,
      _ => FunetCelebrationSignature.share,
    };

    return FunetPressable(
      onTap: () {
        if (action.kind != ReactionKind.more &&
            action.kind != ReactionKind.views) {
          _playSoftBurst(softSig);
        }
        action.onTap?.call();
      },
      scale: 1.0, // scale géré par le chrome parent
      duration: FunetMotion.press,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: AnimatedBuilder(
            animation: _burst,
            builder: (context, child) {
              final t = _burst.value;
              final reduce = FunetMotion.reduce(context);
              final active = _softSignature != null && !reduce && t > 0 && t < 1;
              final scale = active
                  ? (1.0 +
                      0.12 *
                          Curves.easeOutCubic.transform(
                            (t < 0.35 ? t / 0.35 : 1 - (t - 0.35) / 0.65)
                                .clamp(0.0, 1.0),
                          ))
                  : 1.0;
              return Transform.scale(scale: scale, child: child);
            },
            child: action.kind == ReactionKind.comment
                ? FunetCommentGlyph(size: iconSize, color: color)
                : FunetIcon(
                    action.resolvedIcon,
                    size: iconSize,
                    color: color,
                    weight: 500,
                  ),
          ),
        ),
      ),
    );
  }
}
