import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Colonne verticale à droite d’une publication Home (gouttière, hors contenu).
///
/// Présentation : [FunetPublicationReactionRail].
/// Callbacks : [ReactionAction] existants.
class HomeVerticalMiniReactions extends StatelessWidget {
  const HomeVerticalMiniReactions({
    super.key,
    required this.actions,
    this.topPadding = 40,
  });

  final List<ReactionAction> actions;
  final double topPadding;

  static double get railWidth => FunetPublicationReactionRail.reservedWidth();

  /// Ordre officiel : Like · Commentaire · Partage · Télécharger.
  ///
  /// [views] conservé pour compat API — affichage via `_ViewsLabel`.
  static List<ReactionAction> sideActions(
    List<ReactionAction> reactions, {
    required int views,
  }) {
    assert(views >= 0);
    return FunetReactionOrder.apply(reactions);
  }

  static String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(0)}K';
    }
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      width: railWidth,
      child: FunetPublicationReactionRail.fromActions(
        actions,
        topSpacing: topPadding,
        showCircle: false,
      ),
    );
  }
}

/// Publication Home : contenu à gauche, réactions verticales à droite.
class HomeMirroredPostRow extends StatelessWidget {
  const HomeMirroredPostRow({
    super.key,
    required this.content,
    required this.sideReactions,
    this.horizontalPadding = 0,
  });

  final Widget content;
  final List<ReactionAction> sideReactions;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: content),
          const SizedBox(width: 14),
          HomeVerticalMiniReactions(actions: sideReactions),
        ],
      ),
    );
  }
}
