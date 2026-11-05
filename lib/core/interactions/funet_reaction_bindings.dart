import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Wires reaction buttons to Funet interaction UIs.
abstract final class FunetReactionBindings {
  static List<ReactionAction> forPublication(
    BuildContext context,
    Publication post,
  ) {
    final target = FunetContentTarget.fromPublication(post);
    switch (post.type) {
      case PublicationType.fuText:
        return _fuText(context, target, post);
      case PublicationType.discovert:
        return _discovert(context, target, post);
      case PublicationType.photo:
      case PublicationType.longVideo:
        return _standard(context, target, post);
    }
  }

  /// Ordre visible : J'aime · Commentaire · Partage · Trois points.
  ///
  /// [includeDownload] et [includeViews] restent acceptés pour les appelants
  /// existants. Ils n'ajoutent pas de bouton : le téléchargement et
  /// l'enregistrement passent par [FunetInteractions.openMore].
  static List<ReactionAction> forTarget(
    BuildContext context,
    FunetContentTarget target, {
    required String likeLabel,
    required String commentLabel,
    String? shareLabel,
    String? downloadLabel,
    String? viewsLabel,
    bool includeMore = true,
    bool includeShare = true,
    bool includeDownload = true,
    bool includeViews = false,
    VoidCallback? likeTap,
  }) {
    final actions = <ReactionAction>[
      ReactionAction(
        kind: ReactionKind.like,
        label: likeLabel,
        onTap: likeTap ?? () {},
        onLongPress: () => FunetInteractions.openLikers(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.comment,
        label: commentLabel,
        onTap: () => FunetInteractions.openComments(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.share,
        label: shareLabel ?? 'Share',
        onTap: () => FunetInteractions.openShare(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.more,
        label: 'More',
        onTap: () => FunetInteractions.openMore(context, target),
      ),
    ];

    final ordered = FunetReactionOrder.apply(actions);
    // Vues : seulement quand l’appelant le demande (Flow → Pour toi).
    // Live et les autres rangées restent à quatre boutons.
    if (includeViews && viewsLabel != null && viewsLabel.trim().isNotEmpty) {
      ordered.add(
        ReactionAction(
          kind: ReactionKind.views,
          label: viewsLabel,
        ),
      );
    }
    return ordered;
  }

  /// Explore / Home — J'aime · Commentaire · Partage · Trois points.
  static List<ReactionAction> _fuText(
    BuildContext context,
    FunetContentTarget target,
    Publication post,
  ) =>
      forTarget(
        context,
        target,
        likeLabel: '${post.likes}',
        commentLabel: '${post.comments}',
        shareLabel: '${post.shares}',
        includeViews: false,
      );

  static List<ReactionAction> _discovert(
    BuildContext context,
    FunetContentTarget target,
    Publication post,
  ) =>
      forTarget(
        context,
        target,
        likeLabel: '${post.likes}',
        commentLabel: '${post.comments}',
        shareLabel: '${post.shares}',
        likeTap: () => FunetInteractions.toggleDiscovertFavorite(context, post),
      );

  static List<ReactionAction> _standard(
    BuildContext context,
    FunetContentTarget target,
    Publication post,
  ) =>
      forTarget(
        context,
        target,
        likeLabel: '${post.likes}',
        commentLabel: '${post.comments}',
        shareLabel: '${post.shares}',
        includeViews: false,
      );
}
