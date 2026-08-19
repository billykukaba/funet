import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/models/post_models.dart';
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

  static List<ReactionAction> forTarget(
    BuildContext context,
    FunetContentTarget target, {
    required String likeLabel,
    required String commentLabel,
    String? shareLabel,
    String? viewsLabel,
    bool includeMore = true,
    bool includeShare = true,
    bool includeViews = false,
  }) {
    final actions = <ReactionAction>[
      ReactionAction(
        kind: ReactionKind.like,
        label: likeLabel,
        contentId: target.id,
        onTap: () {}, // toggle local géré par LikeReactionButton
        onLongPress: () => FunetInteractions.openLikers(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.comment,
        label: commentLabel,
        onTap: () => FunetInteractions.openComments(context, target),
      ),
    ];

    if (includeViews && viewsLabel != null) {
      actions.add(
        ReactionAction(kind: ReactionKind.views, label: viewsLabel),
      );
    }

    if (includeShare) {
      actions.add(
        ReactionAction(
          kind: ReactionKind.share,
          label: shareLabel ?? 'Share',
          onTap: () => FunetInteractions.openShare(context, target),
        ),
      );
    }

    if (includeMore) {
      actions.add(
        ReactionAction(
          kind: ReactionKind.more,
          label: 'More',
          onTap: () => FunetInteractions.openMore(context, target),
        ),
      );
    }

    return actions;
  }

  /// Explore / Home — pas d’icône Vue dans la rangée (vues sous la publication).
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
        includeShare: true,
        includeMore: true,
        includeViews: false,
      );

  static List<ReactionAction> _discovert(
    BuildContext context,
    FunetContentTarget target,
    Publication post,
  ) =>
      [
        ReactionAction(
          kind: ReactionKind.favorite,
          label: '${post.likes}',
          contentId: post.id,
          onTap: () => FunetInteractions.toggleDiscovertFavorite(context, post),
        ),
        ReactionAction(
          kind: ReactionKind.comment,
          label: '${post.comments}',
          onTap: () => FunetInteractions.openComments(context, target),
        ),
        ReactionAction(
          kind: ReactionKind.share,
          label: '${post.shares}',
          onTap: () => FunetInteractions.openShare(context, target),
        ),
      ];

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
