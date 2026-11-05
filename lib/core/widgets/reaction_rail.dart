import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/favorite_reaction_button.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';

enum ReactionKind { like, favorite, comment, views, share, download, more }

class ReactionAction {
  const ReactionAction({
    required this.kind,
    required this.label,
    this.onTap,
    this.onLongPress,
    this.icon,
  });

  final ReactionKind kind;
  final String label;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final IconData? icon;

  IconData get resolvedIcon {
    if (icon != null) return icon!;
    switch (kind) {
      case ReactionKind.like:
        return FunetReactionCatalog.iconFor(FunetReactionType.like);
      case ReactionKind.comment:
        return FunetReactionCatalog.iconFor(FunetReactionType.comment);
      case ReactionKind.share:
        return FunetReactionCatalog.iconFor(FunetReactionType.share);
      case ReactionKind.download:
        return FunetReactionCatalog.iconFor(FunetReactionType.download);
      case ReactionKind.favorite:
        return FunetSymbols.star;
      case ReactionKind.views:
        return FunetSymbols.visibility;
      case ReactionKind.more:
        return FunetSymbols.moreHoriz;
    }
  }
}

class ReactionRail extends StatelessWidget {
  const ReactionRail({
    super.key,
    required this.actions,
    this.compact = false,
  });

  final List<ReactionAction> actions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final count = actions.length;
        const verticalPad = 8.0;
        final available = maxH.isFinite
            ? (maxH - verticalPad * 2).clamp(80.0, 600.0)
            : (compact ? 160.0 : 200.0);

        final spacing = compact ? 6.0 : 8.0;
        final buttonSize = ((available - spacing * (count - 1)) / count)
            .clamp(compact ? 30.0 : 34.0, compact ? 38.0 : 44.0);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: verticalPad),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                _ReactionItem(
                  action: actions[i],
                  size: buttonSize,
                  compact: compact,
                ),
                if (i != actions.length - 1) SizedBox(height: spacing),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ReactionItem extends StatelessWidget {
  const _ReactionItem({
    required this.action,
    required this.size,
    required this.compact,
  });

  final ReactionAction action;
  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (action.kind == ReactionKind.like) {
      return LikeReactionButton(
        size: size,
        label: action.label,
        compact: compact,
        onLiked: action.onTap,
        onHoldLikers: action.onLongPress,
      );
    }

    if (action.kind == ReactionKind.favorite) {
      return FavoriteReactionButton(
        size: size,
        label: action.label,
        compact: compact,
        onFavorited: action.onTap,
      );
    }

    return _FloatingReactionButton(
      action: action,
      size: size,
      compact: compact,
    );
  }
}

class _FloatingReactionButton extends StatefulWidget {
  const _FloatingReactionButton({
    required this.action,
    required this.size,
    required this.compact,
  });

  final ReactionAction action;
  final double size;
  final bool compact;

  @override
  State<_FloatingReactionButton> createState() => _FloatingReactionButtonState();
}

class _FloatingReactionButtonState extends State<_FloatingReactionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? 0.92 : (_hovered ? 1.08 : 1.0);
    final iconSize =
        FunetReactionGlyphTokens.iconSizeInCircle(widget.size);
    final iconColor = FunetColors.cyan.withValues(alpha: _hovered ? 1 : 0.88);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.action.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          scale: scale,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: widget.size,
                height: widget.size,
                child: Center(
                  child: FunetReactionGlyph.forReactionKind(
                    widget.action.kind,
                    size: iconSize,
                    color: iconColor,
                  ),
                ),
              ),
              if (!widget.compact) ...[
                const SizedBox(height: 3),
                Text(
                  widget.action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.72),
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
