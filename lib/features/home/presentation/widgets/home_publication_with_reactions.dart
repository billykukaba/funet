import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_reaction_column.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// Média + colonne de réactions dans le même bloc (même hauteur, pas d’overflow).
///
/// ```
/// [          vidéo / média          ][ réactions ]
/// ```
/// Hauteur = largeur média ÷ [mediaAspectRatio].
class HomePublicationWithReactions extends StatelessWidget {
  const HomePublicationWithReactions({
    super.key,
    required this.media,
    required this.reactions,
    this.mediaAspectRatio = 16 / 9,
    this.gap = 8,
  });

  final Widget media;
  final List<ReactionAction> reactions;
  final double mediaAspectRatio;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        if (!maxW.isFinite || maxW <= 0) {
          return const SizedBox.shrink();
        }

        final railW = FunetReactionColumn.reservedWidth(maxW);
        final safeGap = gap.clamp(4.0, 12.0);
        // Ne jamais dépasser la largeur parent (pas de clamp qui élargit).
        var mediaW = maxW - railW - safeGap;
        var usedRail = railW;
        if (mediaW < 120) {
          // Écrans très étroits : réduire le rail avant de casser le média.
          usedRail = (maxW * 0.14).clamp(40.0, railW);
          mediaW = maxW - usedRail - safeGap;
        }
        mediaW = mediaW.clamp(1.0, maxW);
        final mediaH = mediaW / mediaAspectRatio;

        return SizedBox(
          width: maxW,
          height: mediaH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: mediaW,
                child: media,
              ),
              SizedBox(width: safeGap),
              SizedBox(
                width: usedRail,
                child: FunetReactionColumn(actions: reactions),
              ),
            ],
          ),
        );
      },
    );
  }
}
