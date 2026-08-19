import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Pied de carte : réactions sociales + présence JARVIS (bas droite).
class PublicationCardFooter extends StatelessWidget {
  const PublicationCardFooter({
    super.key,
    required this.publication,
    required this.reactions,
    this.buttonSize = FunetReactionChrome.homeButtonSize,
    this.spacing = FunetReactionChrome.homeSpacing,
    this.showReactions = true,
  });

  final FunetPublicationContext publication;
  final List<ReactionAction> reactions;
  final double buttonSize;
  final double spacing;
  final bool showReactions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showReactions && reactions.isNotEmpty)
            Expanded(
              child: HomeReactionCluster(
                actions: reactions,
                axis: Axis.horizontal,
                buttonSize: buttonSize,
                spacing: spacing,
              ),
            )
          else
            const Spacer(),
          Padding(
            padding: EdgeInsets.only(
              left: 8,
              top: math.max(0.0, (buttonSize - 24) / 2),
            ),
            child: JarvisPublicationButton(publication: publication),
          ),
        ],
      ),
    );
  }
}
