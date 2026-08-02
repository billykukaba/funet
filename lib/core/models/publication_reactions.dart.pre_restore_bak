import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Reaction sets per publication type (Funet official rules).
abstract final class PublicationReactions {
  const PublicationReactions._();

  static List<ReactionAction> forPublication(
    BuildContext context,
    Publication post,
  ) =>
      FunetReactionBindings.forPublication(context, post);
}
