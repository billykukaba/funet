import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// ===============================================================
/// FUNET — PHOTO PUBLICATION LAYOUT
/// ===============================================================
///
/// Géométrie officielle des publications photo Home.
///
/// Référence : spécification visuelle FUNET/X.
///
/// IMPORTANT :
/// Ce composant ne modifie aucune donnée de publication.
/// Il contrôle uniquement la présentation.
///
/// Variantes :
/// 1. description courte
/// 2. description moyenne
/// 3. description longue
///
/// Le média conserve son ratio existant.
/// La colonne de réactions occupe son espace réservé.
/// ===============================================================

enum FunetPhotoDescriptionLength {
  short,
  medium,
  long,
}

/// Classe une légende existante (aucune donnée modifiée).
///
/// long : plusieurs lignes ou plus de 140 caractères (règle Home existante).
/// medium : plus de 80 caractères.
/// short : le reste.
FunetPhotoDescriptionLength funetPhotoDescriptionLengthFor(String caption) {
  final text = caption.trim();
  if (text.contains('\n') || text.length > 140) {
    return FunetPhotoDescriptionLength.long;
  }
  if (text.length > 80) return FunetPhotoDescriptionLength.medium;
  return FunetPhotoDescriptionLength.short;
}

class FunetPhotoPublicationMetrics {
  const FunetPhotoPublicationMetrics({
    required this.horizontalMargin,
    required this.reactionColumnWidth,
    required this.reactionCircleSize,
    required this.reactionIconSize,
    required this.reactionCountSize,
    required this.reactionVerticalGap,
    required this.reactionTopSpace,
    required this.mediaRadius,
    required this.mediaReactionGap,
  });

  final double horizontalMargin;
  final double reactionColumnWidth;
  final double reactionCircleSize;
  final double reactionIconSize;
  final double reactionCountSize;
  final double reactionVerticalGap;
  final double reactionTopSpace;
  final double mediaRadius;
  final double mediaReactionGap;

  static const FunetPhotoPublicationMetrics mobile =
      FunetPhotoPublicationMetrics(
    horizontalMargin: 16,
    reactionColumnWidth: 54,
    reactionCircleSize: 46,
    reactionIconSize: 23,
    reactionCountSize: 13.5,
    reactionVerticalGap: 17,
    reactionTopSpace: 24,
    mediaRadius: 19,
    mediaReactionGap: 4,
  );

  /// Colonne réduite (52) sous 360 px de large — cercle 46 inchangé.
  static const double compactReactionColumnWidth = 52;
}

/// ===============================================================
/// PUBLICATION
/// ===============================================================

class FunetSinglePhotoPublication extends StatelessWidget {
  const FunetSinglePhotoPublication({
    super.key,
    required this.photo,
    required this.description,
    required this.reactions,
    required this.descriptionLength,
    this.header,
    this.footer,
    this.horizontalMargin,
  });

  final Widget photo;

  /// Widget de description existant.
  ///
  /// Le contenu n'est pas recréé ici.
  final Widget description;

  final FunetPhotoReactionColumn reactions;

  final FunetPhotoDescriptionLength descriptionLength;

  final Widget? header;
  final Widget? footer;

  /// Marge interne effective si le parent applique déjà une partie
  /// des 16 px (défaut : [FunetPhotoPublicationMetrics.horizontalMargin]).
  final double? horizontalMargin;

  @override
  Widget build(BuildContext context) {
    const metrics = FunetPhotoPublicationMetrics.mobile;
    final margin = horizontalMargin ?? metrics.horizontalMargin;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final contentWidth = (width - (margin * 2)).clamp(0.0, width);

        final columnWidth = width < 360
            ? FunetPhotoPublicationMetrics.compactReactionColumnWidth
            : metrics.reactionColumnWidth;

        final mediaWidth =
            (contentWidth - columnWidth - metrics.mediaReactionGap)
                .clamp(0.0, contentWidth);

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: margin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (header != null) ...[
                header!,
                const SizedBox(height: 10),
              ],
              description,
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: mediaWidth,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        metrics.mediaRadius,
                      ),
                      child: photo,
                    ),
                  ),
                  SizedBox(
                    width: metrics.mediaReactionGap,
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: metrics.reactionTopSpace,
                      ),
                      child: reactions,
                    ),
                  ),
                ],
              ),
              if (footer != null) ...[
                const SizedBox(height: 10),
                footer!,
              ],
            ],
          ),
        );
      },
    );
  }
}

/// ===============================================================
/// REACTION COLUMN
/// ===============================================================

class FunetPhotoReactionColumn extends StatelessWidget {
  const FunetPhotoReactionColumn({
    super.key,
    required this.items,
  });

  /// Réutilise les [ReactionAction] existants (icône, compteur, callback)
  /// via [FunetPublicationReactionMapper] — aucune logique recréée.
  factory FunetPhotoReactionColumn.fromActions(
    List<ReactionAction> actions, {
    Key? key,
  }) {
    return FunetPhotoReactionColumn(
      key: key,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          actions,
        ))
          FunetPhotoReactionItem(
            icon: reaction.icon,
            count: reaction.count,
            onTap: reaction.onPressed,
            active: reaction.isActive,
            semanticLabel: reaction.semanticLabel,
          ),
      ],
    );
  }

  final List<FunetPhotoReactionItem> items;

  @override
  Widget build(BuildContext context) {
    const metrics = FunetPhotoPublicationMetrics.mobile;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < items.length; index++) ...[
          items[index],
          if (index != items.length - 1)
            SizedBox(
              height: metrics.reactionVerticalGap,
            ),
        ],
      ],
    );
  }
}

/// ===============================================================
/// REACTION ITEM
/// ===============================================================

class FunetPhotoReactionItem extends StatefulWidget {
  const FunetPhotoReactionItem({
    super.key,
    required this.icon,
    required this.count,
    required this.onTap,
    this.active = false,
    this.semanticLabel,
  });

  final IconData icon;
  final String count;
  final VoidCallback onTap;
  final bool active;
  final String? semanticLabel;

  @override
  State<FunetPhotoReactionItem> createState() => _FunetPhotoReactionItemState();
}

class _FunetPhotoReactionItemState extends State<FunetPhotoReactionItem>
    with SingleTickerProviderStateMixin {
  // Même micro-pression que le rail Home existant.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
    reverseDuration: const Duration(milliseconds: 170),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: 0.91,
  ).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _controller.forward();
    await _controller.reverse();
    if (!mounted) return;
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    const metrics = FunetPhotoPublicationMetrics.mobile;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scale,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _handleTap,
                customBorder: const CircleBorder(),
                child: Container(
                  width: metrics.reactionCircleSize,
                  height: metrics.reactionCircleSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(
                      alpha: 0.085,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.20,
                      ),
                      width: 0.8,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    widget.icon,
                    size: metrics.reactionIconSize,
                    color: widget.active
                        ? const Color(0xFF19A9FF)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            widget.count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(
                alpha: 0.88,
              ),
              fontSize: metrics.reactionCountSize,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
