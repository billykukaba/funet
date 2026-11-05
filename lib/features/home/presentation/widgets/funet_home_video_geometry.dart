import 'package:flutter/material.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/core/widgets/reactions/funet_comment_icon.dart';
import 'package:funet/core/widgets/reactions/funet_more_icon.dart';
import 'package:funet/core/widgets/reactions/funet_share_icon.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

/// ============================================================
/// FUNET — PUBLICATION VIDÉO COURTE HOME
/// ============================================================
///
/// Une seule forme pour toute vidéo courte dans Home,
/// y compris les vidéos Flow affichées dans ce fil.
///
/// Grille horizontale partagée avec la photo unique
/// ([FunetHomeGeometry]) :
///   0,30 + 6,28 + 0,14 + 1,28 = 8,00
///
/// hauteur / largeur du cadre = 1,8
/// rayon = 5 % de la largeur du cadre
///
/// 92 % de l’écran ne tient pas à côté de la colonne de réactions.
/// La largeur est celle du cadre photo déjà validé.
///
/// Le lecteur, les réactions et le flux Flow immersif ne sont pas
/// reconstruits ici. Vidéos ≥ 30 min : autre géométrie.
/// ============================================================

class FunetHomeVideoGeometry {
  static const double phoneWidth = 8.0;

  /// Même marge, largeur, écart et colonne que la photo unique.
  static const double leftSpace = FunetHomeGeometry.leftSpace;
  static const double videoWidth = FunetHomeGeometry.contentWidth;
  static const double contentReactionGap = FunetHomeGeometry.contentReactionGap;
  static const double reactionSpace = FunetHomeGeometry.reactionSpace;

  /// hauteur / largeur du cadre vidéo.
  static const double videoHeightOverWidth = 1.8;

  /// largeur / hauteur du cadre (pas de la source).
  static const double videoAspectRatio = 1 / videoHeightOverWidth;

  /// Hauteur = videoWidth / ratio (pas left+vidéo).
  static const double videoHeight = videoWidth / videoAspectRatio;

  /// Présentation — réactions Home communes.
  static const double reactionDiameter = FunetHomeGeometry.reactionDiameter;
  static const double reactionIconSize = FunetHomeGeometry.reactionIconSize;
  static const double reactionVerticalGap =
      FunetHomeGeometry.reactionVerticalGap;

  /// 5 % de la largeur du cadre. Bordure FUNET inchangée.
  static const double cornerRadius = videoWidth * 0.05;

  /// Seuil officiel : vidéos Home sous 30 minutes.
  static const Duration maxHomeVideoDuration = Duration(minutes: 30);

  static bool validateWidth() {
    const total = leftSpace + videoWidth + contentReactionGap + reactionSpace;
    return (total - phoneWidth).abs() < 0.000001;
  }

  static double scaleFor(double availableWidth) => availableWidth / phoneWidth;

  static bool isUnderThirtyMinutes(Duration duration) =>
      duration < maxHomeVideoDuration;
}

/// Quatre actions de la colonne vidéo, dans l’ordre de la référence.
const List<ReactionKind> funetHomeVideoActionOrder = [
  ReactionKind.like,
  ReactionKind.comment,
  ReactionKind.share,
  ReactionKind.more,
];

/// Compteur lisible. Les libellés déjà abrégés sont conservés.
/// Un texte sans chiffre (ex. « Partager ») n’est pas affiché comme compteur.
String? funetHomeVideoCountLabel(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(trimmed)) {
    return RegExp(r'\d').hasMatch(trimmed) ? trimmed : null;
  }
  final value = int.tryParse(trimmed.replaceAll(RegExp(r'[^0-9]'), ''));
  if (value == null) return null;
  if (value >= 1000000) {
    return '${_videoCountCompact(value / 1000000)} M';
  }
  if (value >= 1000) return '${_videoCountCompact(value / 1000)} K';
  return '$value';
}

String _videoCountCompact(double n) {
  final text = n.toStringAsFixed(1).replaceAll('.', ',');
  return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
}

/// ============================================================
/// BOUTON RÉACTION VIDÉO
/// ============================================================
///
/// Colonne à droite du cadre : icône blanche, compteur blanc dessous.
/// Cœur à la place du pouce. Le J’aime passe par [LikeReactionButton].

class FunetHomeVideoReaction extends StatelessWidget {
  const FunetHomeVideoReaction({
    super.key,
    required this.kind,
    required this.scale,
    this.count,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  final ReactionKind kind;
  final String? count;
  final double scale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconPx =
        (FunetHomeGeometry.reactionIconSize * scale * 1.25).clamp(28.0, 34.0);
    final countGap = 3.0;
    final countSize = (FunetHomeGeometry.reactionCountFontSize * scale)
        .clamp(11.0, 13.0);
    final hasCount = count != null && count!.isNotEmpty;

    final icon = switch (kind) {
      ReactionKind.like => LikeReactionButton(
          size: iconPx,
          iconSize: iconPx,
          compact: true,
          inactiveColor: Colors.white,
          onLiked: onTap,
          onHoldLikers: onLongPress,
        ),
      ReactionKind.comment => FunetCommentIcon(
          size: iconPx,
          color: Colors.white,
        ),
      ReactionKind.share => FunetShareIcon(
          size: iconPx,
          color: Colors.white,
        ),
      ReactionKind.more => FunetMoreIcon(
          size: iconPx,
          color: Colors.white,
        ),
      _ => const SizedBox.shrink(),
    };

    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        key: ValueKey('home-video-action-${kind.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: kind == ReactionKind.like ? null : onTap,
        onLongPress: kind == ReactionKind.like ? null : onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              if (hasCount) ...[
                SizedBox(height: countGap),
                SizedBox(
                  width: FunetHomeVideoGeometry.reactionSpace * scale,
                  child: Text(
                    count!,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: countSize,
                      fontWeight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// ============================================================
/// COLONNE RÉACTIONS VIDÉO
/// ============================================================

class FunetHomeVideoReactionColumn extends StatelessWidget {
  const FunetHomeVideoReactionColumn({
    super.key,
    required this.scale,
    required this.items,
  });

  final double scale;
  final List<FunetHomeVideoReaction> items;

  factory FunetHomeVideoReactionColumn.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    Key? key,
  }) {
    ReactionAction? of(ReactionKind kind) {
      for (final action in actions) {
        if (action.kind == kind) return action;
      }
      return null;
    }

    return FunetHomeVideoReactionColumn(
      key: key,
      scale: scale,
      items: [
        for (final kind in funetHomeVideoActionOrder)
          if (of(kind) case final action?)
            FunetHomeVideoReaction(
              kind: kind,
              count: kind == ReactionKind.more
                  ? null
                  : funetHomeVideoCountLabel(action.label),
              scale: scale,
              onTap: action.onTap,
              onLongPress: action.onLongPress,
              semanticLabel: switch (kind) {
                ReactionKind.like => 'J’aime',
                ReactionKind.comment => 'Commentaires',
                ReactionKind.share => 'Partager',
                ReactionKind.more => 'Plus d’options',
                _ => kind.name,
              },
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: FunetHomeVideoGeometry.reactionSpace * scale,
      height: FunetHomeVideoGeometry.videoHeight * scale,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < items.length; index++) ...[
              items[index],
              if (index != items.length - 1)
                SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// PUBLICATION VIDÉO HOME
/// ============================================================

class FunetHomeVideoPublication extends StatelessWidget {
  const FunetHomeVideoPublication({
    super.key,
    required this.video,
    required this.reactions,
  });

  final Widget video;

  /// Actions métier existantes — géométrie seule.
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = FunetHomeVideoGeometry.scaleFor(width);

        assert(
          FunetHomeVideoGeometry.validateWidth(),
          'FUNET Home video geometry is invalid.',
        );

        final leftSpace = FunetHomeVideoGeometry.leftSpace * scale;
        final videoWidth = FunetHomeVideoGeometry.videoWidth * scale;
        final gap = FunetHomeVideoGeometry.contentReactionGap * scale;
        final height = FunetHomeVideoGeometry.videoHeight * scale;
        final radius = FunetHomeVideoGeometry.cornerRadius * scale;

        final columnWidth = FunetHomeVideoGeometry.reactionSpace * scale;
        const edgeInset = 10.0;
        final columnLeft = leftSpace + videoWidth - columnWidth - edgeInset;

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: leftSpace),
                  SizedBox(
                    width: videoWidth,
                    height: height,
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
                  SizedBox(width: gap + columnWidth),
                ],
              ),
              Positioned(
                left: columnLeft,
                top: 0,
                width: columnWidth,
                height: height,
                child: FunetHomeVideoReactionColumn.fromActions(
                  reactions,
                  scale: scale,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
