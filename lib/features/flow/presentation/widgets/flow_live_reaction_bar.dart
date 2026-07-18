import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_comment_icon.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/flow/presentation/widgets/flow_reaction_constants.dart';

/// Bottom reaction row — live streams only.
class FlowLiveReactionBar extends StatelessWidget {
  const FlowLiveReactionBar({
    super.key,
    required this.actions,
  });

  final List<ReactionAction> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final action in actions) _LiveReactionChip(action: action),
        ],
      ),
    );
  }
}

class _LiveReactionChip extends StatefulWidget {
  const _LiveReactionChip({required this.action});

  final ReactionAction action;

  @override
  State<_LiveReactionChip> createState() => _LiveReactionChipState();
}

class _LiveReactionChipState extends State<_LiveReactionChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    if (widget.action.kind == ReactionKind.like) {
      return LikeReactionButton(
        size: FlowReactionLayout.liveChipSize,
        label: widget.action.label,
        compact: true,
        inactiveColor: FunetColors.white,
        onLiked: widget.action.onTap,
        onHoldLikers: widget.action.onLongPress,
      );
    }

    final scale = _pressed ? 0.92 : 1.0;
    const iconColor = FunetColors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.action.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 140),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: FlowReactionLayout.liveChipSize,
              height: FlowReactionLayout.liveChipSize,
              child: Center(
                child: widget.action.kind == ReactionKind.comment
                    ? const FunetCommentGlyph(
                        size: FlowReactionLayout.liveIconSize,
                        color: FunetColors.white,
                      )
                    : Icon(
                        widget.action.resolvedIcon,
                        size: FlowReactionLayout.liveIconSize,
                        color: iconColor,
                      ),
              ),
            ),
            Text(
              widget.action.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
