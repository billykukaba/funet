import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_multi_photo_geometry.dart';

/// ============================================================
/// FUNET — HOME — VIDÉO LONGUE (≥ 30 min → 10 h)
/// ============================================================
///
/// Structure YouTube mobile (identité FUNET) :
///   1. Vidéo pleine largeur intérieure
///   2. Infos (avatar · titre · créateur/meta · ⋮)
///   3. Aperçu IA
///   4. Réactions horizontales
///
/// Marges = multi-photo 3+ : inset 0,28 · média largeur 7,44 m
/// Hauteur = largeur / ratio source (pas de cadre 4:3 fixe).
/// ============================================================

enum FunetHomeLongVideoShape {
  /// Ratio ≥ ~1,01 (ex. 16:9, 4:3).
  landscape,

  /// Ratio ≈ 1.
  square,

  /// Ratio &lt; 1 — présentation dédiée, hauteur plafonnée.
  vertical,
}

class FunetHomeLongVideoGeometry {
  static const double phoneWidth = 8.0;

  /// Aligné sur [FunetMultiPhotoGeometry.threeLeftInset] (3 photos / fusion).
  static const double leftInset = FunetMultiPhotoGeometry.threeLeftInset;
  static const double rightInset = FunetMultiPhotoGeometry.threeRightMargin;

  /// Largeur intérieure fixe (pleine largeur utile).
  static const double videoWidth = FunetMultiPhotoGeometry.threeMediaWidth;

  /// Fallback quand aucune métadonnée de ratio n’est disponible (réf. YouTube).
  static const double fallbackLandscapeAspect = 16 / 9;

  /// Au-delà : landscape.
  static const double landscapeMinAspect = 1.01;

  /// En deçà : vertical.
  static const double verticalMaxAspect = 0.99;

  /// Plafond hauteur / largeur pour sources verticales (évite publication trop haute).
  static const double maxVerticalHeightFactor = 1.25;

  /// Réactions — mêmes métriques Home.
  static const double reactionDiameter = FunetHomeGeometry.reactionDiameter;
  static const double reactionIconSize = FunetHomeGeometry.reactionIconSize;
  static const double reactionGap = FunetHomeGeometry.reactionVerticalGap;

  /// Espacements verticaux compactés (Phase 1B).
  static const double videoInfoGap = 0.10;
  static const double infoReactionGap = 0.10;
  static const double infoToBelowGap = 0.08;

  static const double reactionLeftOffset = leftInset;
  static const double cornerRadius = FunetHomeGeometry.cornerRadius;

  static const Duration minLongHomeVideoDuration = Duration(minutes: 30);
  static const Duration maxLongHomeVideoDuration = Duration(hours: 10);

  static const double reactionRowHeight = 1.2;
  /// Titre jusqu’à 2 lignes + meta.
  static const double infoRowHeight = 1.10;
  /// Aperçu IA.
  static const double belowInfoHeight = 0.65;
  /// Marge OverflowBox (évite overflow titre long / densité police).
  static const double chromeSafety = 0.25;

  static bool validateGeometry() {
    final total = leftInset + videoWidth + rightInset;
    return (total - phoneWidth).abs() < 0.000001;
  }

  static double scaleFor(double availableWidth) =>
      availableWidth / phoneWidth;

  static bool isLongHomeVideo(Duration duration) =>
      duration >= minLongHomeVideoDuration &&
      duration <= maxLongHomeVideoDuration;

  /// Extrait `width/height` depuis une URL type picsum `…/W/H`.
  ///
  /// Meilleure métadonnée disponible hors lecteur vidéo réel.
  static double? aspectRatioFromMediaUrl(String mediaUrl) {
    final uri = Uri.tryParse(mediaUrl.trim());
    if (uri == null) return null;
    final segments = uri.pathSegments;
    if (segments.length < 2) return null;
    final height = int.tryParse(segments.last);
    final width = int.tryParse(segments[segments.length - 2]);
    if (width == null || height == null || width <= 0 || height <= 0) {
      return null;
    }
    return width / height;
  }

  /// Ratio effectif : URL → sinon [fallbackLandscapeAspect].
  static double resolveAspectRatio(String mediaUrl, {double? override}) {
    if (override != null && override > 0) return override;
    return aspectRatioFromMediaUrl(mediaUrl) ?? fallbackLandscapeAspect;
  }

  static FunetHomeLongVideoShape shapeFor(double aspectRatio) {
    if (aspectRatio < verticalMaxAspect) return FunetHomeLongVideoShape.vertical;
    if (aspectRatio > landscapeMinAspect) {
      return FunetHomeLongVideoShape.landscape;
    }
    return FunetHomeLongVideoShape.square;
  }

  /// Hauteur du cadre vidéo (mètres) pour une largeur [videoWidth].
  static double videoHeightMeters(double aspectRatio) {
    final a = aspectRatio <= 0 ? fallbackLandscapeAspect : aspectRatio;
    final natural = videoWidth / a;
    if (shapeFor(a) == FunetHomeLongVideoShape.vertical) {
      final maxH = videoWidth * maxVerticalHeightFactor;
      return math.min(natural, maxH);
    }
    return natural;
  }

  /// Cadre = ratio source (landscape/square) → cover remplit sans bande.
  /// Vertical plafonné → cover remplit la largeur (recadrage haut/bas si besoin).
  static BoxFit imageFitFor(double aspectRatio) => BoxFit.cover;

  static double chromeHeightMeters() =>
      videoInfoGap +
      infoRowHeight +
      infoToBelowGap +
      belowInfoHeight +
      infoReactionGap +
      reactionRowHeight +
      chromeSafety;

  static double blockHeightMeters(double aspectRatio) =>
      videoHeightMeters(aspectRatio) + chromeHeightMeters();
}

/// ============================================================
/// RÉACTION
/// ============================================================

class FunetHomeLongVideoReaction extends StatelessWidget {
  const FunetHomeLongVideoReaction({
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
/// RÉACTIONS HORIZONTALES
/// ============================================================

class FunetHomeLongVideoReactionRow extends StatelessWidget {
  const FunetHomeLongVideoReactionRow({
    super.key,
    required this.scale,
    required this.items,
  });

  final double scale;
  final List<FunetHomeLongVideoReaction> items;

  factory FunetHomeLongVideoReactionRow.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    Key? key,
  }) {
    return FunetHomeLongVideoReactionRow(
      key: key,
      scale: scale,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          FunetReactionOrder.apply(actions),
        ))
          FunetHomeLongVideoReaction(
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
    return FunetHomeReactionRow(
      scale: scale,
      leftInsetMeters: FunetHomeLongVideoGeometry.reactionLeftOffset,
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
/// INFOS SOUS VIDÉO
/// ============================================================

class FunetHomeLongVideoInfoRow extends StatelessWidget {
  const FunetHomeLongVideoInfoRow({
    super.key,
    required this.scale,
    required this.avatar,
    required this.title,
    required this.metaLine,
    this.onMore,
    this.trailing,
  });

  final double scale;
  final Widget avatar;
  final String title;
  final String metaLine;
  final VoidCallback? onMore;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final gap = 0.18 * scale;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        avatar,
        SizedBox(width: gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.2,
                ),
              ),
              if (metaLine.trim().isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  metaLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                    height: 1.15,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null)
          trailing!
        else if (onMore != null)
          IconButton(
            onPressed: onMore,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            tooltip: 'Plus',
            icon: const Icon(
              Icons.more_vert_rounded,
              color: Color(0xFF94A3B8),
              size: 22,
            ),
          ),
      ],
    );
  }
}

/// ============================================================
/// PUBLICATION VIDÉO LONGUE
/// ============================================================

class FunetHomeLongVideoPublication extends StatelessWidget {
  const FunetHomeLongVideoPublication({
    super.key,
    required this.video,
    required this.reactions,
    this.aspectRatio = FunetHomeLongVideoGeometry.fallbackLandscapeAspect,
    this.info,
    this.belowInfo,
  });

  final Widget video;
  final List<ReactionAction> reactions;

  /// Ratio largeur/hauteur de la source (URL ou override test).
  final double aspectRatio;

  final Widget? info;
  final Widget? belowInfo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final scale = FunetHomeLongVideoGeometry.scaleFor(availableWidth);

        assert(
          FunetHomeLongVideoGeometry.validateGeometry(),
          'FUNET long video geometry is invalid.',
        );

        final inset = FunetHomeLongVideoGeometry.leftInset * scale;
        final videoWidth = FunetHomeLongVideoGeometry.videoWidth * scale;
        final videoHeight =
            FunetHomeLongVideoGeometry.videoHeightMeters(aspectRatio) * scale;
        final videoInfoGap = FunetHomeLongVideoGeometry.videoInfoGap * scale;
        final infoReactionGap =
            FunetHomeLongVideoGeometry.infoReactionGap * scale;
        final infoToBelow = FunetHomeLongVideoGeometry.infoToBelowGap * scale;
        final radius = FunetHomeLongVideoGeometry.cornerRadius * scale;

        return SizedBox(
          width: availableWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: inset),
                child: SizedBox(
                  width: videoWidth,
                  height: videoHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: FunetHomeGeometry.mediaBorderColor.withValues(
                          alpha: FunetHomeGeometry.mediaBorderOpacity,
                        ),
                        width: FunetHomeGeometry.mediaBorderWidthPx,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: video,
                    ),
                  ),
                ),
              ),
              if (info != null) ...[
                SizedBox(height: videoInfoGap),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: inset),
                  child: info,
                ),
              ],
              if (belowInfo != null) ...[
                SizedBox(height: infoToBelow),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: inset),
                  child: belowInfo,
                ),
              ],
              SizedBox(height: infoReactionGap),
              FunetHomeLongVideoReactionRow.fromActions(
                reactions,
                scale: scale,
              ),
            ],
          ),
        );
      },
    );
  }
}
