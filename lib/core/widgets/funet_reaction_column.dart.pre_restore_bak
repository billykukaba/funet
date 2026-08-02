import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Colonne de réactions contenue dans la hauteur du média (Explore vidéo).
///
/// Utilise [HomeReactionCluster.expandToFill] pour répartir chaque cercle
/// dans la hauteur disponible — aucun RenderFlex overflow possible.
/// Si la hauteur est trop faible, les actions secondaires passent dans Plus.
class FunetReactionColumn extends StatelessWidget {
  const FunetReactionColumn({
    super.key,
    required this.actions,
    this.maxButtonSize = 44,
    this.minButtonSize = 32,
  });

  final List<ReactionAction> actions;
  final double maxButtonSize;
  final double minButtonSize;

  /// Largeur réservée à la colonne (cercle + compteur + marge).
  static double reservedWidth(double parentWidth) {
    if (parentWidth < 360) return 48;
    if (parentWidth < 420) return 52;
    if (parentWidth < 800) return 56;
    return 60;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH = constraints.maxHeight;
        final maxW = constraints.maxWidth;
        if (!maxH.isFinite || maxH <= 0 || !maxW.isFinite || maxW <= 0) {
          return const SizedBox.shrink();
        }

        final visible = _fitActions(actions, maxH, maxW);
        if (visible.isEmpty) return const SizedBox.shrink();

        final cellH = maxH / visible.length;
        final buttonSize = math.min(
          maxButtonSize,
          math.min(maxW, cellH) * 0.92,
        );

        return HomeReactionCluster(
          actions: visible,
          expandToFill: true,
          buttonSize: buttonSize.clamp(minButtonSize, maxButtonSize),
          compact: true,
        );
      },
    );
  }

  List<ReactionAction> _fitActions(
    List<ReactionAction> all,
    double maxH,
    double maxW,
  ) {
    if (all.isEmpty) return const [];

    for (final candidate in _candidateSets(all)) {
      final cellH = maxH / candidate.length;
      final size = math.min(maxButtonSize, math.min(maxW, cellH) * 0.92);
      if (size >= minButtonSize - 0.5) return candidate;
    }

    return _minimalSet(all);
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
    final more = _mergedMore(all);

    return [
      if (like != null) like,
      if (comment != null) comment,
      if (share != null) share,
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

    // Ne pas promouvoir views / actions sans onTap (sinon Plus mort).
    final secondary = all.where((a) {
      if (a.onTap == null && a.onLongPress == null) return false;
      return a.kind != ReactionKind.like &&
          a.kind != ReactionKind.favorite &&
          a.kind != ReactionKind.comment &&
          a.kind != ReactionKind.share &&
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
