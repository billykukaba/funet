import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Colonne de réactions contenue dans la hauteur du média (Home).
///
/// Présentation : [FunetPublicationReactionRail] (géométrie officielle).
/// Callbacks : [ReactionAction] existants inchangés.
/// Si la hauteur est trop faible, les actions secondaires passent dans Plus.
class FunetReactionColumn extends StatelessWidget {
  const FunetReactionColumn({
    super.key,
    required this.actions,
    this.maxButtonSize = 46,
    this.minButtonSize = 46,
  });

  final List<ReactionAction> actions;
  final double maxButtonSize;
  final double minButtonSize;

  /// Largeur réservée à la colonne (cercle 46 + marge compteur).
  static double reservedWidth(double parentWidth) {
    return FunetPublicationReactionRail.reservedWidth(parentWidth);
  }

  static const double _circle = 46;
  static const double _counterBlock = 16; // 3 gap + ~13 text
  static const double _spacing = 16;
  static const double _top = 40;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        if (!maxH.isFinite || maxH <= 0 || !maxW.isFinite || maxW <= 0) {
          return const SizedBox.shrink();
        }

        final visible = _fitActions(actions, maxH);
        if (visible.isEmpty) return const SizedBox.shrink();

        // Plus bas que le bord haut, sans déborder les publications courtes.
        final top = _top.clamp(0.0, maxH * 0.18);

        return Align(
          alignment: Alignment.topCenter,
          child: FunetPublicationReactionRail.fromActions(
            visible,
            topSpacing: top,
            showCircle: false,
          ),
        );
      },
    );
  }

  List<ReactionAction> _fitActions(List<ReactionAction> all, double maxH) {
    if (all.isEmpty) return const [];

    for (final candidate in _candidateSets(all)) {
      if (_heightFor(candidate.length) <= maxH + 0.5) {
        return candidate;
      }
    }
    return _minimalSet(all);
  }

  double _heightFor(int n) {
    if (n <= 0) return 0;
    return _top +
        n * (_circle + _counterBlock) +
        (n - 1) * _spacing;
  }

  Iterable<List<ReactionAction>> _candidateSets(
    List<ReactionAction> all,
  ) sync* {
    yield all;

    final essentials = _essentials(all);
    if (essentials.length < all.length) yield essentials;

    final tight = _tightEssentials(all);
    if (tight.length < essentials.length) yield tight;
  }

  List<ReactionAction> _essentials(List<ReactionAction> all) {
    final like = _firstOf(all, ReactionKind.like) ??
        _firstOf(all, ReactionKind.favorite);
    final comment = _firstOf(all, ReactionKind.comment);
    final share = _firstOf(all, ReactionKind.share);
    final download = _firstOf(all, ReactionKind.download);
    final more = _mergedMore(all);

    return [
      if (like != null) like,
      if (comment != null) comment,
      if (share != null) share,
      if (download != null) download,
      if (more != null) more,
    ];
  }

  List<ReactionAction> _tightEssentials(List<ReactionAction> all) {
    final like = _firstOf(all, ReactionKind.like) ??
        _firstOf(all, ReactionKind.favorite) ??
        all.first;
    final comment = _firstOf(all, ReactionKind.comment);
    final more = _mergedMore(all);
    return [
      like,
      if (comment != null) comment,
      if (more != null) more,
    ];
  }

  List<ReactionAction> _minimalSet(List<ReactionAction> all) {
    final like = _firstOf(all, ReactionKind.like) ??
        _firstOf(all, ReactionKind.favorite) ??
        all.first;
    final more = _mergedMore(all);
    return [
      like,
      if (more != null) more,
    ];
  }

  ReactionAction? _firstOf(List<ReactionAction> all, ReactionKind kind) {
    for (final a in all) {
      if (a.kind == kind) return a;
    }
    return null;
  }

  ReactionAction? _mergedMore(List<ReactionAction> all) {
    final existing = _firstOf(all, ReactionKind.more);
    if (existing != null) return existing;

    final secondary = all.where((a) {
      if (a.onTap == null && a.onLongPress == null) return false;
      return a.kind != ReactionKind.like &&
          a.kind != ReactionKind.favorite &&
          a.kind != ReactionKind.comment &&
          a.kind != ReactionKind.share &&
          a.kind != ReactionKind.download &&
          a.kind != ReactionKind.views;
    }).toList();

    if (secondary.isEmpty) return null;
    final first = secondary.first;
    return ReactionAction(
      kind: ReactionKind.more,
      label: first.label,
      onTap: first.onTap,
      onLongPress: first.onLongPress,
    );
  }
}
