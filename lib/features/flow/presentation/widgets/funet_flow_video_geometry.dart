import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

/// ============================================================
/// FUNET — FLOW — VIDÉO IMMERSIVE (Phase C)
/// ============================================================
///
/// Téléphone :
///     largeur = 8 m
///
/// Vidéo :
///     largeur = 8 m (pleine largeur disponible)
///     hauteur = hauteur viewport sous la barre Flow
///
/// Réactions :
///     largeur rail ≈ 1 m
///     position = superposées à droite, à l’intérieur du média
///     orientation = verticale
///     cercles = conservés
/// ============================================================

class FunetFlowVideoGeometry {
  static const double phoneWidth = 8.0;

  /// Pleine largeur — plus de colonne 7+1.
  static const double videoWidth = 8.0;
  static const double videoHeight = 8.0;

  /// Largeur réservée au rail superposé (droite).
  static const double reactionSpace = 1.0;

  /// Inset droit du rail depuis le bord média.
  static const double reactionRightInset = 0.08;

  /// Marge basse du rail (au-dessus des métadonnées / safe area).
  static const double reactionBottomInset = 1.35;

  /// Cercle Flow cible ~46 px @ largeur 390 (scale 48.75).
  static const double reactionDiameter = 0.94;

  /// Icône 24 px dans le cercle 46 px. Le cercle reste.
  static const double reactionIconSize = 0.49;

  /// Espacement vertical officiel Flow.
  static const double reactionGap = 0.20;

  /// Immersion plein cadre — coins discrets (pas de « carte » inset).
  static const double cornerRadius = 0.0;

  static bool validateGeometry() {
    return videoWidth == phoneWidth && reactionSpace > 0;
  }

  static double scaleFor(double availableWidth) => availableWidth / phoneWidth;

  static double cornerRadiusFor(double availableWidth) =>
      cornerRadius * scaleFor(availableWidth);

  /// Largeur du rail réactions (px).
  static double reactionRailWidthFor(double availableWidth) =>
      reactionSpace * scaleFor(availableWidth);

  /// Padding droit réservé aux métadonnées pour ne pas passer sous les réactions.
  static double metaRightInsetFor(double availableWidth) =>
      reactionRailWidthFor(availableWidth) +
      (reactionRightInset * scaleFor(availableWidth));
}

/// ============================================================
/// RÉACTION FLOW — délègue à [FunetHomeReaction]
/// ============================================================

class FunetFlowReaction extends StatelessWidget {
  const FunetFlowReaction({
    super.key,
    required this.icon,
    required this.scale,
    this.count,
    this.onTap,
    this.onLongPress,
    this.active = false,
    this.kind,
    this.semanticLabel,
  });

  final IconData icon;
  final String? count;
  final double scale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool active;
  final ReactionKind? kind;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return FunetHomeReaction(
      icon: icon,
      count: count,
      scale: scale,
      onTap: onTap,
      onLongPress: onLongPress,
      active: active,
      kind: kind,
      semanticLabel: semanticLabel,
      // Flow conserve les cercles (Phase B2 / C).
      showCircle: true,
      diameterMeters: FunetFlowVideoGeometry.reactionDiameter,
      iconSizeMeters: FunetFlowVideoGeometry.reactionIconSize,
    );
  }
}

/// ============================================================
/// COLONNE DES RÉACTIONS — rail vertical (superposé au média)
/// ============================================================

class FunetFlowReactionColumn extends StatelessWidget {
  const FunetFlowReactionColumn({
    super.key,
    required this.scale,
    required this.items,
  });

  final double scale;
  final List<FunetFlowReaction> items;

  factory FunetFlowReactionColumn.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    Key? key,
  }) {
    return FunetFlowReactionColumn(
      key: key,
      scale: scale,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          actions,
        ))
          FunetFlowReaction(
            icon: reaction.icon,
            count: reaction.count.isEmpty ? null : reaction.count,
            scale: scale,
            onTap: reaction.onPressed,
            onLongPress: reaction.onLongPress,
            active: reaction.isActive,
            kind: reaction.kind,
            semanticLabel: reaction.semanticLabel,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = FunetFlowVideoGeometry.reactionGap * scale;

    // scaleDown : conserve ~46 px quand l’espace suffit ; évite l’overflow
    // Live (bottomInset + 5 items) sans refonte Flow ni réduction forcée.
    return SizedBox(
      width: FunetFlowVideoGeometry.reactionSpace * scale,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < items.length; index++) ...[
              items[index],
              if (index != items.length - 1) SizedBox(height: gap),
            ],
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// PUBLICATION VIDÉO FLOW — pleine largeur + réactions superposées
/// ============================================================

class FunetFlowVideoPublication extends StatelessWidget {
  const FunetFlowVideoPublication({
    super.key,
    required this.video,
    required this.reactions,
  });

  final Widget video;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final scale = FunetFlowVideoGeometry.scaleFor(availableWidth);

        assert(
          FunetFlowVideoGeometry.validateGeometry(),
          'FUNET Flow video geometry is invalid.',
        );

        final referenceHeight = FunetFlowVideoGeometry.videoHeight * scale;
        final height =
            constraints.maxHeight.isFinite && constraints.maxHeight > 0
                ? constraints.maxHeight
                : referenceHeight;

        final railWidth = FunetFlowVideoGeometry.reactionSpace * scale;
        final rightInset = FunetFlowVideoGeometry.reactionRightInset * scale;
        final bottomInset = FunetFlowVideoGeometry.reactionBottomInset * scale;

        return SizedBox(
          width: availableWidth,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  FunetFlowVideoGeometry.cornerRadius * scale,
                ),
                child: video,
              ),
              Positioned(
                right: rightInset,
                top: 0,
                bottom: bottomInset,
                width: railWidth,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FunetFlowReactionColumn.fromActions(
                    reactions,
                    scale: scale,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
