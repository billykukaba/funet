import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/widgets/favorite_reaction_button.dart';
import 'package:funet/core/widgets/funet_animated_count.dart';
import 'package:funet/core/widgets/funet_comment_icon.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Réactions hors contenu — cercle + compteur officiel sous le bouton.
class HomeReactionCluster extends StatelessWidget {
  const HomeReactionCluster({
    super.key,
    required this.actions,
    this.axis = Axis.vertical,
    this.compact = true,
    this.buttonSize = 44,
    this.spacing = 10,
    this.iconColor,
    this.expandToFill = false,
    this.showCounts = true,
  });

  final List<ReactionAction> actions;
  final Axis axis;
  final bool compact;
  final double buttonSize;
  final double spacing;
  final Color? iconColor;
  final bool expandToFill;
  final bool showCounts;

  static const double countSlot = 14;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    if (expandToFill && axis == Axis.vertical) {
      return Column(
        children: [
          for (final action in actions)
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final reserve =
                        showCounts && _hasCount(action) ? countSlot : 0.0;
                    final size = math.min(
                      buttonSize,
                      math.min(
                        constraints.maxWidth,
                        math.max(0.0, constraints.maxHeight - reserve),
                      ),
                    );
                    if (size <= 0) return const SizedBox.shrink();
                    return _CircledReactionButton(
                      action: action,
                      size: size,
                      compact: compact,
                      iconColor: iconColor,
                      softShadow: size >= 38,
                      showCount: showCounts,
                    );
                  },
                ),
              ),
            ),
        ],
      );
    }

    if (axis == Axis.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            _CircledReactionButton(
              action: actions[i],
              size: buttonSize,
              compact: compact,
              iconColor: iconColor,
              showCount: showCounts,
            ),
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) SizedBox(height: spacing),
          _CircledReactionButton(
            action: actions[i],
            size: buttonSize,
            compact: compact,
            iconColor: iconColor,
            showCount: showCounts,
          ),
        ],
      ],
    );
  }

  static bool _hasCount(ReactionAction action) {
    if (action.kind == ReactionKind.more) return false;
    return action.label.trim().isNotEmpty;
  }
}

class _CircledReactionButton extends StatelessWidget {
  const _CircledReactionButton({
    required this.action,
    required this.size,
    required this.compact,
    this.iconColor,
    this.softShadow = true,
    this.showCount = true,
  });

  final ReactionAction action;
  final double size;
  final bool compact;
  final Color? iconColor;
  final bool softShadow;
  final bool showCount;

  bool get _displayCount {
    if (!showCount || action.kind == ReactionKind.more) return false;
    return action.label.trim().isNotEmpty;
  }

  int? get _parsedCount {
    final cleaned = action.label.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    final color = (iconColor ?? FunetColorRoles.reactionIcon).withOpacity(0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: FunetColorRoles.reactionCircleFill,
            border: Border.all(color: FunetColorRoles.reactionCircleBorder),
            boxShadow: softShadow ? FunetShadows.soft : null,
          ),
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          child: SizedBox(
            width: size,
            height: size,
            child: _buildInner(),
          ),
        ),
        if (_displayCount) ...[
          const SizedBox(height: 2),
          SizedBox(
            width: math.max(size, 40),
            child: FunetAnimatedCount(
              value: _parsedCount ?? 0,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.1,
                color: color,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInner() {
    final color = iconColor ?? FunetColorRoles.reactionIcon;

    if (action.kind == ReactionKind.like) {
      return LikeReactionButton(
        size: size * 0.78,
        label: null,
        compact: true,
        inactiveColor: color,
        contentId: action.contentId,
        baseCount: _parsedCount,
        onLiked: action.onTap,
        onHoldLikers: action.onLongPress,
      );
    }
    if (action.kind == ReactionKind.favorite) {
      return FavoriteReactionButton(
        size: size * 0.78,
        label: null,
        compact: true,
        publicationId: action.contentId,
        onFavorited: action.onTap,
      );
    }

    final iconSize = size * 0.42;

    return _SoftCelebratePressable(
      signature: action.kind == ReactionKind.comment
          ? FunetCelebrationSignature.comment
          : action.kind == ReactionKind.share
              ? FunetCelebrationSignature.share
              : null,
      onTap: action.onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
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
    );
  }
}

/// Press + micro-burst comment/share (non bloquant).
class _SoftCelebratePressable extends StatefulWidget {
  const _SoftCelebratePressable({
    required this.child,
    this.onTap,
    this.signature,
  });

  final Widget child;
  final VoidCallback? onTap;
  final FunetCelebrationSignature? signature;

  @override
  State<_SoftCelebratePressable> createState() =>
      _SoftCelebratePressableState();
}

class _SoftCelebratePressableState extends State<_SoftCelebratePressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  List<FunetParticleSpec> _particles = const [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FunetCelebration.soft,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _particles = const []);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onTap?.call();
    final sig = widget.signature;
    if (sig == null || FunetMotion.reduce(context)) return;
    setState(() {
      _particles = FunetCelebration.particlesFor(
        sig,
        reduce: false,
        seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
      );
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: _handleTap,
      scale: FunetMotion.microPressScale,
      duration: FunetMotion.fast,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final particleT =
              _particles.isEmpty ? 0.0 : ((t - 0.05) / 0.85).clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (particleT > 0)
                FunetCelebrationLayer(
                  progress: particleT,
                  particles: _particles,
                  extent: 72,
                ),
              child!,
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}
