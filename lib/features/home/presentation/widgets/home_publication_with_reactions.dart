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

        var usedRail = FunetReactionColumn.reservedWidth(maxW);
        var safeGap = gap.clamp(4.0, 12.0);
        var mediaW = maxW - usedRail - safeGap;

        // Écrans très étroits : réduire rail puis gap jusqu’à tenir.
        if (mediaW < 120) {
          usedRail = (maxW * 0.14).clamp(36.0, usedRail);
          mediaW = maxW - usedRail - safeGap;
        }
        if (mediaW < 80) {
          safeGap = 4;
          usedRail = (maxW * 0.12).clamp(32.0, usedRail);
          mediaW = maxW - usedRail - safeGap;
        }

        // Garantir : mediaW + gap + rail <= maxW (jamais clamp vers le haut).
        if (mediaW < 1) {
          mediaW = 1;
          usedRail = (maxW - mediaW - safeGap).clamp(32.0, usedRail);
        }
        final total = mediaW + safeGap + usedRail;
        if (total > maxW) {
          mediaW = (maxW - usedRail - safeGap).clamp(1.0, maxW);
        }

        final mediaH = mediaW / mediaAspectRatio;

        return SizedBox(
          width: maxW,
          height: mediaH,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: mediaW, child: media),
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
