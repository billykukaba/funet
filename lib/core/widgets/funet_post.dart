import 'package:flutter/material.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Separated publication + reaction layout — zero borders, lines, or frames.
///
/// Normal: content 80% (flex 8) · reactions 20% (flex 2)
/// Long / live: content 90% (flex 9) · reactions 10% (flex 1)
class FunetPost extends StatelessWidget {
  const FunetPost({
    super.key,
    required this.content,
    required this.reactions,
    this.isLongVideo = false,
    this.aspectRatio = 10 / 5,
    this.minHeight = 220,
  });

  final Widget content;
  final List<ReactionAction> reactions;
  final bool isLongVideo;
  final double aspectRatio;
  final double minHeight;

  int get _contentFlex => isLongVideo ? 9 : 8;
  int get _reactionFlex => isLongVideo ? 1 : 2;

  double get _gap => isLongVideo ? 14 : 20;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight,
              maxWidth: constraints.maxWidth,
            ),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: _contentFlex,
                    child: _PublicationSection(child: content),
                  ),
                  SizedBox(width: _gap),
                  Expanded(
                    flex: _reactionFlex,
                    child: FunetReactionSection(
                      reactions: reactions,
                      compact: isLongVideo,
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

/// Publication floats on [#050505] — no stroke, glow frame, or fill box.
class _PublicationSection extends StatelessWidget {
  const _PublicationSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: child,
      ),
    );
  }
}

/// Icons only — no column box, divider, or cyan outline.
class FunetReactionSection extends StatelessWidget {
  const FunetReactionSection({
    super.key,
    required this.reactions,
    this.compact = false,
  });

  final List<ReactionAction> reactions;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.transparent,
      child: Center(
        child: ReactionRail(
          actions: reactions,
          compact: compact,
        ),
      ),
    );
  }
}
