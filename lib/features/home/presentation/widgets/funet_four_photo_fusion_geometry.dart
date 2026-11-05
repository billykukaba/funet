import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_fusion_photos_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';

/// ============================================================
/// FUNET — HOME — PUBLICATION PHOTO 4 IMAGES
/// ============================================================
///
/// Géométrie inset (respiration discrète) :
///
///   inset G/D   = 0,28 / 0,28
///   mediaWidth  = 7,44 m
///   mediaHeight = 7,44 m
///   ratio       = 1:1
///
/// Grille 2 × 2 — cases conceptuelles ≈ 3,72 × 3,72 m
/// Séparateur fond feed ; coins arrondis extérieurs.
/// Réactions horizontales sous le média, alignées au cadre.
/// ============================================================

class FunetFourPhotoFusionGeometry {
  static const double phoneWidth = 8.0;

  static const double leftInset = FunetFusionGeometry.leftInset;
  static const double rightMargin = FunetFusionGeometry.rightMargin;
  static const double mediaWidth = FunetFusionGeometry.mediaWidth;
  static const double mediaHeight = FunetFusionGeometry.mediaHeight;

  /// Case conceptuelle (moitié du média, hors séparateur).
  static const double cellWidth = mediaWidth / 2;
  static const double cellHeight = mediaHeight / 2;

  /// ratio = mediaWidth / mediaHeight
  static const double ratio = mediaWidth / mediaHeight;

  static const double cornerRadius = FunetFusionGeometry.cornerRadius;

  /// Séparateur interne visible (mètres).
  static const double separator = FunetFusionGeometry.separator;

  /// Compat ancien nom.
  static const double photoSeparator = separator;

  static const double reactionDiameter = FunetHomeGeometry.reactionDiameter;
  static const double reactionIconSize = FunetHomeGeometry.reactionIconSize;
  static const double reactionGap = FunetHomeGeometry.reactionVerticalGap;

  static const double contentReactionGap = 0.18;

  static double scaleFor(double availableWidth) =>
      availableWidth / phoneWidth;

  static double cornerRadiusFor(double availableWidth) =>
      cornerRadius * scaleFor(availableWidth);

  static double separatorFor(double availableWidth) =>
      separator * scaleFor(availableWidth);

  static double leftInsetFor(double availableWidth) =>
      leftInset * scaleFor(availableWidth);

  static double rightMarginFor(double availableWidth) =>
      rightMargin * scaleFor(availableWidth);

  /// Largeur cellule après séparateur vertical.
  static double cellWidthFor(double availableWidth) =>
      (mediaWidth * scaleFor(availableWidth) -
          separatorFor(availableWidth)) /
      2;

  /// Hauteur cellule après séparateur horizontal.
  static double cellHeightFor(double availableWidth) =>
      (mediaHeight * scaleFor(availableWidth) -
          separatorFor(availableWidth)) /
      2;

  static bool validateGeometry() {
    const total = leftInset + mediaWidth + rightMargin;
    return (total - phoneWidth).abs() < 1e-9 &&
        (mediaWidth - mediaHeight).abs() < 1e-9 &&
        (ratio - 1.0).abs() < 1e-9 &&
        (cellWidth * 2 - mediaWidth).abs() < 1e-9 &&
        (cellHeight * 2 - mediaHeight).abs() < 1e-9;
  }
}

/// ============================================================
/// UNE PHOTO
/// ============================================================

class FunetFourPhotoCell extends StatelessWidget {
  const FunetFourPhotoCell({
    super.key,
    required this.photo,
  });

  final Widget photo;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(child: photo);
  }
}

/// ============================================================
/// GRILLE 4 PHOTOS — 2 × 2, cases égales (≈ 4 × 4 m)
/// ============================================================

class FunetFourPhotoGrid extends StatelessWidget {
  const FunetFourPhotoGrid({
    super.key,
    required this.photos,
  }) : assert(
          photos.length == 4,
          'FunetFourPhotoGrid requires exactly 4 photos.',
        );

  final List<Widget> photos;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : width;
        final sep = FunetFourPhotoFusionGeometry.separatorFor(width);
        final cellW = (width - sep) / 2;
        final cellH = (height - sep) / 2;
        final outer = FunetFourPhotoFusionGeometry.cornerRadiusFor(width);
        final radii = <BorderRadius>[
          FunetPhotoGridCellRadii.fourTopLeft(outer, outer),
          FunetPhotoGridCellRadii.fourTopRight(outer, outer),
          FunetPhotoGridCellRadii.fourBottomLeft(outer, outer),
          FunetPhotoGridCellRadii.fourBottomRight(outer, outer),
        ];

        Widget cell(int index) => SizedBox(
              width: cellW,
              height: cellH,
              child: FunetPhotoGridCellClip(
                borderRadius: radii[index],
                child: FunetFourPhotoCell(photo: photos[index]),
              ),
            );

        return ClipRRect(
          borderRadius: BorderRadius.circular(outer),
          child: SizedBox(
            width: width,
            height: height,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: cellH,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cell(0),
                      FunetPhotoGridGap(size: sep),
                      cell(1),
                    ],
                  ),
                ),
                FunetPhotoGridGap(size: sep, axis: Axis.vertical),
                SizedBox(
                  height: cellH,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cell(2),
                      FunetPhotoGridGap(size: sep),
                      cell(3),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ============================================================
/// RÉACTION — délègue à [FunetHomeReaction]
/// ============================================================

class FunetFourPhotoReaction extends StatelessWidget {
  const FunetFourPhotoReaction({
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
      showCircle: false,
    );
  }
}

/// ============================================================
/// RÉACTIONS HORIZONTALES — délègue à [FunetHomeReactionRow]
/// ============================================================

class FunetFourPhotoReactionRow extends StatelessWidget {
  const FunetFourPhotoReactionRow({
    super.key,
    required this.scale,
    required this.items,
    this.leftInsetMeters = FunetHomeGeometry.reactionRowLeftInset,
  });

  final double scale;
  final List<FunetFourPhotoReaction> items;
  final double leftInsetMeters;

  factory FunetFourPhotoReactionRow.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    double leftInsetMeters = FunetHomeGeometry.reactionRowLeftInset,
    Key? key,
  }) {
    return FunetFourPhotoReactionRow(
      key: key,
      scale: scale,
      leftInsetMeters: leftInsetMeters,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          FunetReactionOrder.apply(actions),
        ))
          FunetFourPhotoReaction(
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
    // Une seule ligne, alignée à gauche sous le média (Home : sans cercle).
    return FunetHomeReactionRow(
      scale: scale,
      leftInsetMeters: leftInsetMeters,
      showCircle: false,
      items: [
        for (final item in items)
          FunetHomeReaction(
            icon: item.icon,
            count: item.count,
            scale: scale,
            onTap: item.onTap,
            onLongPress: item.onLongPress,
            active: item.active,
            kind: item.kind,
            semanticLabel: item.semanticLabel,
            showCircle: false,
          ),
      ],
    );
  }
}

/// ============================================================
/// PUBLICATION HOME — 4 PHOTOS (cadre inset 7,44 × 7,44)
/// ============================================================

class FunetFourPhotoPublication extends StatelessWidget {
  const FunetFourPhotoPublication({
    super.key,
    required this.photos,
    required this.reactions,
    this.onOpen,
    this.onPhotoTap,
  }) : assert(
          photos.length == 4,
          'FunetFourPhotoPublication requires exactly 4 photos.',
        );

  final List<Widget> photos;
  final List<ReactionAction> reactions;
  final VoidCallback? onOpen;
  final ValueChanged<int>? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final feedPadding =
        HomeExploreLayout.feedHorizontalPadding(phoneWidth);
    final scale = FunetFourPhotoFusionGeometry.scaleFor(phoneWidth);
    final mediaH =
        FunetFourPhotoFusionGeometry.mediaHeight * scale;
    final leftInset =
        FunetFourPhotoFusionGeometry.leftInsetFor(phoneWidth);
    final rightMargin =
        FunetFourPhotoFusionGeometry.rightMarginFor(phoneWidth);
    final gap =
        FunetFourPhotoFusionGeometry.contentReactionGap * scale;
    final reactionPadPx =
        (leftInset - feedPadding).clamp(0.0, double.infinity);

    Widget tile(int index) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (onPhotoTap != null) {
            onPhotoTap!(index);
          } else {
            onOpen?.call();
          }
        },
        child: photos[index],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: mediaH,
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: phoneWidth,
            maxWidth: phoneWidth,
            child: Transform.translate(
              offset: Offset(-feedPadding, 0),
              child: SizedBox(
                width: phoneWidth,
                height: mediaH,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: leftInset,
                    right: rightMargin,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onOpen,
                      child: FunetFourPhotoGrid(
                        photos: [
                          tile(0),
                          tile(1),
                          tile(2),
                          tile(3),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: gap),
        Padding(
          padding: EdgeInsets.only(left: reactionPadPx),
          child: FunetFourPhotoReactionRow.fromActions(
            reactions,
            scale: scale,
            leftInsetMeters: 0,
          ),
        ),
      ],
    );
  }
}

/// Média 4 photos à partir d’URLs — [BoxFit.cover], sans déformation.
class FunetFourPhotoMedia extends StatelessWidget {
  const FunetFourPhotoMedia({
    super.key,
    required this.imageUrls,
    required this.reactions,
    this.onOpen,
    this.onPhotoTap,
  }) : assert(imageUrls.length == 4);

  final List<String> imageUrls;
  final List<ReactionAction> reactions;
  final VoidCallback? onOpen;
  final ValueChanged<int>? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    Widget photo(String url) {
      return ColoredBox(
        color: const Color(0xFF0A1120),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return const ColoredBox(color: Color(0xFF1A2332));
          },
        ),
      );
    }

    return FunetFourPhotoPublication(
      reactions: reactions,
      onOpen: onOpen,
      onPhotoTap: onPhotoTap,
      photos: [
        photo(imageUrls[0]),
        photo(imageUrls[1]),
        photo(imageUrls[2]),
        photo(imageUrls[3]),
      ],
    );
  }
}
