import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

export 'package:funet/core/widgets/funet_reaction_catalog.dart';

/// ============================================================
/// FUNET — WIDGETS DU SYSTÈME DE RÉACTIONS
/// ============================================================
///
/// Home / Flow : enclosed / outlinedCircle = true
/// Tendances / Découvrir : false
/// ============================================================

/// Alias d’ordre — délègue au catalogue.
abstract final class FunetReactionOrder {
  static List<FunetReactionType> get standard => [
        for (final spec in FunetReactionCatalog.ordered) spec.type,
      ];

  /// Réordonne les [ReactionAction] selon l’ordre officiel
  /// (like → comment → share → download), puis conserve les autres kinds.
  static List<ReactionAction> apply(List<ReactionAction> actions) {
    ReactionAction? of(ReactionKind kind) {
      for (final action in actions) {
        if (action.kind == kind) return action;
      }
      return null;
    }

    final ordered = <ReactionAction>[
      if (of(ReactionKind.like) != null) of(ReactionKind.like)!,
      if (of(ReactionKind.comment) != null) of(ReactionKind.comment)!,
      if (of(ReactionKind.share) != null) of(ReactionKind.share)!,
      if (of(ReactionKind.download) != null) of(ReactionKind.download)!,
    ];

    final known = {
      ReactionKind.like,
      ReactionKind.comment,
      ReactionKind.share,
      ReactionKind.download,
    };
    for (final action in actions) {
      if (!known.contains(action.kind)) {
        ordered.add(action);
      }
    }
    return ordered;
  }

  static ReactionKind toKind(FunetReactionType type) {
    switch (type) {
      case FunetReactionType.like:
        return ReactionKind.like;
      case FunetReactionType.comment:
        return ReactionKind.comment;
      case FunetReactionType.share:
        return ReactionKind.share;
      case FunetReactionType.download:
        return ReactionKind.download;
    }
  }
}

/// Bouton de réaction commun.
///
/// [enclosed] / [outlinedCircle] : Home/Flow = true, Tendances = false.
class FunetReactionButton extends StatefulWidget {
  const FunetReactionButton({
    super.key,
    required this.type,
    required this.outlinedCircle,
    required this.iconSize,
    this.count,
    this.onTap,
    this.active = false,
    this.semanticLabel,
  });

  final FunetReactionType type;
  final String? count;

  /// true = Home / Flow (cercle) · false = Tendances / Découvrir.
  final bool outlinedCircle;
  final double iconSize;
  final VoidCallback? onTap;
  final bool active;
  final String? semanticLabel;

  bool get enclosed => outlinedCircle;

  @override
  State<FunetReactionButton> createState() => _FunetReactionButtonState();
}

class _FunetReactionButtonState extends State<FunetReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _pop = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.14)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.14, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    widget.onTap?.call();
    if (!mounted) return;
    if (FunetMotion.reduce(context)) return;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final isLike = widget.type == FunetReactionType.like;
    final Color? colorOverride = widget.active
        ? (isLike ? FunetColorRoles.likeActive : FunetColors.primary)
        : null;

    // Cercle ~46 px quand icône 24 (Home / Flow).
    final circleSize = widget.iconSize * (46 / 24);

    final iconWidget = AnimatedBuilder(
      animation: _pop,
      builder: (context, child) {
        return Transform.scale(scale: _pop.value, child: child);
      },
      child: FunetReactionGlyph.forType(
        widget.type,
        size: widget.iconSize,
        active: widget.active,
        color: colorOverride,
        semanticLabel: widget.semanticLabel ?? widget.type.name,
      ),
    );

    final visual = widget.outlinedCircle
        ? Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.34),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
              ),
            ),
            alignment: Alignment.center,
            child: iconWidget,
          )
        : iconWidget;

    // Slot compteur toujours réservé (outlined) → cercles coplanaires en Row.
    const countGap = 5.0;
    const countSlot = 16.0;
    final hasCount = widget.count != null && widget.count!.isNotEmpty;
    final itemWidth =
        widget.outlinedCircle ? circleSize.clamp(44.0, 56.0) : 44.0;

    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel ?? widget.type.name,
      child: FunetPressable(
        onTap: widget.onTap == null ? null : _onTap,
        scale: 0.96,
        child: SizedBox(
          width: itemWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              visual,
              if (widget.outlinedCircle) ...[
                const SizedBox(height: countGap),
                SizedBox(
                  width: itemWidth,
                  height: countSlot,
                  child: hasCount
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Text(
                            widget.count!,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.0,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ] else if (hasCount) ...[
                const SizedBox(height: countGap),
                Text(
                  widget.count!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.0,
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

/// Rangée Tendances / Découvrir — icônes sans cercle, ordre catalogue.
class FunetTendanceReactionRow extends StatelessWidget {
  const FunetTendanceReactionRow({
    super.key,
    this.likes,
    this.comments,
    this.shares,
    this.downloads,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onDownload,
    this.liked = false,
    this.iconSize = 24,
  });

  final String? likes;
  final String? comments;
  final String? shares;
  final String? downloads;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;
  final bool liked;
  final double iconSize;

  static const double gap = 20;

  @override
  Widget build(BuildContext context) {
    String? countFor(FunetReactionType type) {
      switch (type) {
        case FunetReactionType.like:
          return likes;
        case FunetReactionType.comment:
          return comments;
        case FunetReactionType.share:
          return shares;
        case FunetReactionType.download:
          return downloads;
      }
    }

    VoidCallback? onTapFor(FunetReactionType type) {
      switch (type) {
        case FunetReactionType.like:
          return onLike;
        case FunetReactionType.comment:
          return onComment;
        case FunetReactionType.share:
          return onShare;
        case FunetReactionType.download:
          return onDownload;
      }
    }

    final reactions = FunetReactionCatalog.ordered;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < reactions.length; i++) ...[
          FunetReactionButton(
            type: reactions[i].type,
            count: countFor(reactions[i].type),
            outlinedCircle: false,
            iconSize: iconSize,
            active: reactions[i].type == FunetReactionType.like && liked,
            onTap: onTapFor(reactions[i].type),
            semanticLabel: reactions[i].type.name,
          ),
          if (i != reactions.length - 1) const SizedBox(width: gap),
        ],
      ],
    );
  }
}

/// Colonne / rangée Home / Flow — mêmes types, cercles visibles.
class FunetCircledReactionRow extends StatelessWidget {
  const FunetCircledReactionRow({
    super.key,
    required this.scale,
    this.likes,
    this.comments,
    this.shares,
    this.downloads,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onDownload,
    this.liked = false,
    this.vertical = false,
  });

  final double scale;
  final String? likes;
  final String? comments;
  final String? shares;
  final String? downloads;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onDownload;
  final bool liked;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final iconSize = (0.28 * scale).clamp(20.0, 28.0);
    final gap = (vertical ? 16.0 : (0.25 * scale));

    String? countFor(FunetReactionType type) {
      switch (type) {
        case FunetReactionType.like:
          return likes;
        case FunetReactionType.comment:
          return comments;
        case FunetReactionType.share:
          return shares;
        case FunetReactionType.download:
          return downloads;
      }
    }

    VoidCallback? onTapFor(FunetReactionType type) {
      switch (type) {
        case FunetReactionType.like:
          return onLike;
        case FunetReactionType.comment:
          return onComment;
        case FunetReactionType.share:
          return onShare;
        case FunetReactionType.download:
          return onDownload;
      }
    }

    final buttons = [
      for (final spec in FunetReactionCatalog.ordered)
        FunetReactionButton(
          type: spec.type,
          count: countFor(spec.type),
          outlinedCircle: true,
          iconSize: iconSize,
          active: spec.type == FunetReactionType.like && liked,
          onTap: onTapFor(spec.type),
        ),
    ];

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            buttons[i],
            if (i != buttons.length - 1) SizedBox(height: gap),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          buttons[i],
          if (i != buttons.length - 1) SizedBox(width: gap),
        ],
      ],
    );
  }
}
