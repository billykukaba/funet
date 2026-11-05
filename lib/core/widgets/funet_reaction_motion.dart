import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_comment_icon.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Micro-interaction premium pour commentaire / partage / plus / vues.
///
/// N’altère pas le layout voisin — scale / offset locaux uniquement.
class FunetReactionMotionButton extends StatefulWidget {
  const FunetReactionMotionButton({
    super.key,
    required this.kind,
    required this.size,
    required this.color,
    this.label,
    this.compact = false,
    this.onTap,
    this.icon,
    this.glyphFactor = 0.5,
  });

  final ReactionKind kind;
  final double size;
  final Color color;
  final String? label;
  final bool compact;
  final VoidCallback? onTap;
  final IconData? icon;
  final double glyphFactor;

  @override
  State<FunetReactionMotionButton> createState() =>
      _FunetReactionMotionButtonState();
}

class _FunetReactionMotionButtonState extends State<FunetReactionMotionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FunetMotion.fast,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!FunetMotion.reduce(context)) {
      _controller.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final iconSize = (widget.size * widget.glyphFactor).clamp(18.0, 28.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = reduce ? 1.0 : _controller.value;
            final scale = _scaleAt(t);
            final offset = _offsetAt(t);
            return Transform.translate(
              offset: offset,
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            );
          },
          child: Center(child: _icon(iconSize)),
        ),
      ),
    );
  }

  Widget _icon(double iconSize) {
    if (widget.kind == ReactionKind.comment) {
      return FunetCommentGlyph(size: iconSize, color: widget.color);
    }
    return FunetIcon(
      widget.icon ?? _fallbackIcon,
      size: iconSize,
      color: widget.color,
      weight: 500,
    );
  }

  IconData get _fallbackIcon => switch (widget.kind) {
        ReactionKind.share => FunetSymbols.share,
        ReactionKind.more => FunetSymbols.moreHoriz,
        ReactionKind.views => FunetSymbols.visibility,
        ReactionKind.comment => FunetSymbols.send,
        ReactionKind.like => FunetSymbols.favorite,
        ReactionKind.favorite => FunetSymbols.star,
        ReactionKind.download => Icons.bookmark_border_rounded,
      };

  double _scaleAt(double t) {
    if (t <= 0) return 1;
    if (t < 0.35) {
      final p = Curves.easeInCubic.transform(t / 0.35);
      return 1.0 - 0.1 * p;
    }
    final peak = switch (widget.kind) {
      ReactionKind.share => 1.08,
      ReactionKind.comment => 1.06,
      ReactionKind.more => 1.04,
      _ => 1.05,
    };
    if (t < 0.7) {
      final p = Curves.easeOutCubic.transform((t - 0.35) / 0.35);
      return 0.9 + (peak - 0.9) * p;
    }
    final p = FunetMotion.softSnap.transform((t - 0.7) / 0.3);
    return peak + (1.0 - peak) * p;
  }

  Offset _offsetAt(double t) {
    if (t <= 0 || t >= 1) return Offset.zero;
    final envelope = t < 0.5
        ? Curves.easeOut.transform(t / 0.5)
        : 1.0 - Curves.easeIn.transform((t - 0.5) / 0.5);
    return switch (widget.kind) {
      ReactionKind.share => Offset(
          FunetMotion.shareLiftX * envelope, FunetMotion.shareLiftY * envelope),
      ReactionKind.comment => Offset(0, -1.6 * envelope),
      ReactionKind.more => Offset.zero,
      _ => Offset(0, -1.0 * envelope),
    };
  }
}

/// Apparition douce d’un contenu de feed (publications / sections).
class FunetContentAppear extends StatelessWidget {
  const FunetContentAppear({
    super.key,
    required this.child,
    this.offsetY = 8,
  });

  final Widget child;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    if (FunetMotion.reduce(context)) return child;
    final motion = FunetMotion.duration(context, FunetMotion.appear);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion,
      curve: FunetMotion.softSnap,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, offsetY * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
