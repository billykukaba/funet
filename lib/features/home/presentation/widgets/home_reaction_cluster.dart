import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/widgets/favorite_reaction_button.dart';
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

  /// Couleur des icônes (défaut : blanc, comme Flow → Pour toi).
  final Color? iconColor;

  /// Répartit chaque réaction dans un [Expanded] (jamais d’overflow vertical).
  final bool expandToFill;

  /// Affiche le compteur officiel sous chaque bouton (sauf « Plus »).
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

  @override
  Widget build(BuildContext context) {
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
            child: Text(
              action.label.trim(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.1,
                color: (iconColor ?? FunetColorRoles.reactionIcon)
                    .withOpacity(0.85),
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
        onLiked: action.onTap,
        onHoldLikers: action.onLongPress,
      );
    }
    if (action.kind == ReactionKind.favorite) {
      return FavoriteReactionButton(
        size: size * 0.78,
        label: null,
        compact: true,
        onFavorited: action.onTap,
      );
    }

    final iconSize = size * 0.42;

    return FunetPressable(
      onTap: action.onTap,
      scale: 0.88,
      duration: const Duration(milliseconds: 160),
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
