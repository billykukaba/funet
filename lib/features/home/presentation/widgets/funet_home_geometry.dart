import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// ============================================================
/// FUNET — GÉOMÉTRIE HOME (PHOTO SIMPLE)
/// ============================================================
///
/// Une seule forme pour toute publication à photo unique.
/// La longueur de légende ne change plus le cadre.
///
/// Grille logique 8 (scale = largeur réelle / 8) :
///   0,30 + 6,28 + 0,14 + 1,28 = 8,0
///   hauteur / largeur du cadre = 1,25
///   rayon = 5 % de la largeur du cadre
///
/// 92 % de l’écran ne tient pas à côté de la colonne de réactions
/// sans débordement ni déplacement. La largeur retenue est la plus
/// large déjà validée dans cette grille (6,28).
///
/// Marge gauche, écart et colonne de réactions restent sur la même
/// rangée. Vidéo, texte et multi-photos ne passent pas par ce cadre.
/// ============================================================

/// Métriques horizontales + ratio d’un format photo Home.
class FunetPhotoLayoutMetrics {
  const FunetPhotoLayoutMetrics({
    required this.leftSpace,
    required this.contentWidth,
    required this.contentReactionGap,
    required this.reactionSpace,
    required this.aspectRatio,
    required this.cornerRadius,
  });

  final double leftSpace;
  final double contentWidth;
  final double contentReactionGap;
  final double reactionSpace;

  /// largeur / hauteur du cadre photo uniquement.
  final double aspectRatio;
  final double cornerRadius;

  /// hauteur = contentWidth / aspectRatio (jamais left+photo).
  double get height => contentWidth / aspectRatio;

  bool get isValid {
    final total =
        leftSpace + contentWidth + contentReactionGap + reactionSpace;
    return (total - FunetHomeGeometry.phoneWidth).abs() < 0.000001;
  }
}

class FunetHomeGeometry {
  static const double phoneWidth = 8.0;

  // ---------------------------------------------------------------------------
  // FORME UNIQUE — photo simple (courte, moyenne, légende longue)
  // ---------------------------------------------------------------------------

  /// Respiration gauche — inchangée.
  static const double leftSpace = 0.30;

  /// Largeur du cadre photo (plus large slot déjà compatible avec les réactions).
  static const double contentWidth = 6.28;

  /// Zone réactions — reste à droite du cadre.
  static const double reactionSpace = 1.28;

  /// hauteur / largeur du cadre.
  static const double photoHeightOverWidth = 1.25;

  /// largeur / hauteur du cadre photo uniquement.
  static const double referencePhotoAspectRatio = 1 / photoHeightOverWidth;

  /// Hauteur du cadre = contentWidth / ratio (pas le slot, pas left+photo).
  static const double photoPublicationHeight =
      contentWidth / referencePhotoAspectRatio;

  static const double shortDescriptionHeight = photoPublicationHeight;

  /// Légende longue : même cadre que les autres photos uniques.
  static const double longDescriptionHeight = photoPublicationHeight;

  /// Gap photo → réactions.
  static const double contentReactionGap = 0.14;

  /// 5 % de la largeur du cadre.
  static const double photoCornerRadius = contentWidth * 0.05;

  // Aliases historiques — même forme, plus de seconde proportion.
  static const double mediumLeftSpace = leftSpace;
  static const double mediumContentWidth = contentWidth;
  static const double mediumContentReactionGap = contentReactionGap;
  static const double mediumReactionSpace = reactionSpace;
  static const double mediumPhotoAspectRatio = referencePhotoAspectRatio;
  static const double mediumPhotoPublicationHeight = photoPublicationHeight;
  static const double mediumDescriptionHeight = photoPublicationHeight;
  static const double mediumPhotoCornerRadius = photoCornerRadius;

  // ---------------------------------------------------------------------------
  // DÉCOUVRIR — photo unique centrée, plus large que Home
  // ---------------------------------------------------------------------------
  //
  // Home : contenu 6,28 · Découvrir : contenu 6,72
  // marges latérales égales 0,64 + 0,64
  //   0,64 + 6,72 + 0,64 = 8,0 m

  static const double discoverContentWidth = 6.72;
  static const double discoverSideSpace =
      (phoneWidth - discoverContentWidth) / 2;
  static const double discoverPhotoAspectRatio = referencePhotoAspectRatio;

  /// 5 % de la largeur du cadre Découvrir (placement inchangé).
  static const double discoverPhotoCornerRadius = discoverContentWidth * 0.05;
  static const double discoverPhotoPublicationHeight =
      discoverContentWidth / discoverPhotoAspectRatio;

  static const FunetPhotoLayoutMetrics shortMetrics = FunetPhotoLayoutMetrics(
    leftSpace: leftSpace,
    contentWidth: contentWidth,
    contentReactionGap: contentReactionGap,
    reactionSpace: reactionSpace,
    aspectRatio: referencePhotoAspectRatio,
    cornerRadius: photoCornerRadius,
  );

  static const FunetPhotoLayoutMetrics mediumMetrics = FunetPhotoLayoutMetrics(
    leftSpace: mediumLeftSpace,
    contentWidth: mediumContentWidth,
    contentReactionGap: mediumContentReactionGap,
    reactionSpace: mediumReactionSpace,
    aspectRatio: mediumPhotoAspectRatio,
    cornerRadius: photoCornerRadius,
  );

  /// Réactions partagées (vidéo / Fusion) — ne pas utiliser pour PHOTO SIMPLE.
  static const double reactionDiameter = 0.72;
  /// 24 px @ largeur 390 (scale 48.75).
  static const double reactionIconSize = 0.49;
  static const double reactionVerticalGap = 0.30;
  /// ~13 px @ 390.
  static const double reactionCountFontSize = 0.27;
  static const double reactionCountGap = 0.09;

  /// Largeur d’item horizontale (≥ diamètre) — accueille « 22K » / « 1,2M ».
  static const double reactionItemWidth = 0.92;

  /// Hauteur réservée au compteur (toujours allouée, même vide).
  static const double reactionCountSlotHeight = 0.30;

  /// Inset gauche de la rangée sous un média plein bord.
  static const double reactionRowLeftInset = 0.35;

  /// Réactions PHOTO SIMPLE — même langage visuelle courte / moyenne.
  static const double photoReactionDiameter = 0.98;
  static const double photoReactionIconSize = 0.50;
  static const double photoReactionVerticalGap = 0.25;
  static const double photoReactionCountFontSize = 0.27;
  static const double photoReactionCountGap = 0.07;
  static const double photoReactionItemWidth = 1.12;

  /// Coins arrondis (vidéo / Fusion — inchangé).
  static const double cornerRadius = 0.22;

  /// Séparation média — fine, bleue FUNET, sans glow
  static const Color mediaBorderColor = Color(0xFF00D0FF);
  static const double mediaBorderOpacity = 0.42;
  static const double mediaBorderWidthPx = 1.0;

  /// Courte, moyenne et légende longue : le même cadre.
  static FunetPhotoLayoutMetrics metricsFor(FunetPhotoDescriptionType type) {
    switch (type) {
      case FunetPhotoDescriptionType.short:
      case FunetPhotoDescriptionType.medium:
      case FunetPhotoDescriptionType.multiple:
        return shortMetrics;
    }
  }

  static bool validateWidth() => validateGeometry();

  /// Validation courte + moyenne (tolérance flottante).
  static bool validateGeometry() {
    return shortMetrics.isValid && mediumMetrics.isValid;
  }

  /// Découvrir : marges latérales égales + largeur > Home.
  static bool validateDiscoverGeometry() {
    final total = discoverSideSpace * 2 + discoverContentWidth;
    final widerThanHome = discoverContentWidth > contentWidth &&
        discoverContentWidth > mediumContentWidth;
    return (total - phoneWidth).abs() < 0.000001 && widerThanHome;
  }

  /// Home : marge gauche < zone droite (réactions) — décalage à gauche.
  static bool homeLeftMarginLessThanRight(FunetPhotoLayoutMetrics m) =>
      m.leftSpace < m.reactionSpace;

  /// scale = largeurDisponible / 8
  static double scaleFor(double availableWidth) =>
      availableWidth / phoneWidth;
}

/// Formes photo Home — géométrie média selon la longueur de légende.
enum FunetPhotoDescriptionType {
  short,
  medium,
  multiple,
}

double funetPhotoPublicationHeight(FunetPhotoDescriptionType type) {
  return FunetHomeGeometry.metricsFor(type).height;
}

/// ============================================================
/// RÉACTION
/// ============================================================

class FunetHomeReaction extends StatefulWidget {
  const FunetHomeReaction({
    super.key,
    required this.icon,
    required this.scale,
    this.count,
    this.onTap,
    this.onLongPress,
    this.active = false,
    this.kind,
    this.semanticLabel,
    this.photoSimple = false,
    this.showCircle = true,
    this.diameterMeters,
    this.iconSizeMeters,
  });

  final IconData icon;
  final String? count;
  final double scale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool active;
  final ReactionKind? kind;
  final String? semanticLabel;

  /// true = métriques PHOTO SIMPLE (plus imposantes).
  final bool photoSimple;

  /// Cercles décoratifs — défaut true (Flow). Home passe false.
  final bool showCircle;

  /// Surcharge diamètre (ex. Flow ~0.94 → 46 px).
  final double? diameterMeters;

  /// Surcharge taille icône (ex. Flow ~0.49 → 24 px).
  final double? iconSizeMeters;

  @override
  State<FunetHomeReaction> createState() => _FunetHomeReactionState();
}

class _FunetHomeReactionState extends State<FunetHomeReaction>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _popScale;
  late final Animation<Offset> _nudge;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _liked = widget.active && widget.kind == ReactionKind.like;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.22)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 38,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.22, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 62,
      ),
    ]).animate(_controller);
    final isShare = widget.kind == ReactionKind.share;
    _nudge = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(
          begin: Offset.zero,
          end: Offset(isShare ? 2.0 : 0, isShare ? -2.0 : -1.8),
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: Offset(isShare ? 2.0 : 0, isShare ? -2.0 : -1.8),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant FunetHomeReaction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.kind == ReactionKind.like &&
        widget.active != oldWidget.active) {
      _liked = widget.active;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playFeedback({required bool likeActivate}) {
    if (!mounted) return;
    if (FunetMotion.reduce(context)) {
      _controller.value = 0;
      return;
    }
    if (likeActivate || widget.kind != ReactionKind.like) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 0;
    }
  }

  void _handleTap() {
    final onTap = widget.onTap;
    if (widget.kind == ReactionKind.like) {
      final next = !_liked;
      setState(() => _liked = next);
      _playFeedback(likeActivate: next);
      onTap?.call();
      return;
    }
    // Callback immédiat — feedback en parallèle (partage non retardé).
    onTap?.call();
    _playFeedback(likeActivate: false);
  }

  @override
  Widget build(BuildContext context) {
    final diameter = (widget.diameterMeters ??
            (widget.photoSimple
                ? FunetHomeGeometry.photoReactionDiameter
                : FunetHomeGeometry.reactionDiameter)) *
        widget.scale;
    final iconSize = (widget.iconSizeMeters ??
            (widget.photoSimple
                ? FunetHomeGeometry.photoReactionIconSize
                : FunetHomeGeometry.reactionIconSize)) *
        widget.scale;
    final countGap = (widget.photoSimple
            ? FunetHomeGeometry.photoReactionCountGap
            : FunetHomeGeometry.reactionCountGap) *
        widget.scale;
    final countSize = (widget.photoSimple
            ? FunetHomeGeometry.photoReactionCountFontSize
            : FunetHomeGeometry.reactionCountFontSize) *
        widget.scale;
    final itemWidth = (widget.photoSimple
            ? FunetHomeGeometry.photoReactionItemWidth
            : FunetHomeGeometry.reactionItemWidth) *
        widget.scale;
    final countSlot = FunetHomeGeometry.reactionCountSlotHeight * widget.scale;
    final hasCount =
        widget.count != null && widget.count!.trim().isNotEmpty;
    // Hauteur totale fixe → tous les items d’une Row ont le même top.
    final totalHeight = diameter + countGap + countSlot;

    final isLike = widget.kind == ReactionKind.like;
    final visuallyActive = isLike ? _liked : widget.active;
    final iconColor = isLike && _liked
        ? FunetColorRoles.likeActive
        : visuallyActive
            ? const Color(0xFF19A9FF)
            : Colors.white;
    final ReactionKind? kind = widget.kind;

    return Semantics(
      button: widget.onTap != null || isLike,
      label: widget.semanticLabel,
      child: SizedBox(
        width: itemWidth,
        height: totalHeight,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              key: ValueKey(
                'funet-reaction-circle-'
                '${widget.semanticLabel ?? widget.icon.codePoint}',
              ),
              width: diameter,
              height: diameter,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: _nudge.value,
                    child: Transform.scale(
                      scale: _popScale.value,
                      child: child,
                    ),
                  );
                },
                child: GestureDetector(
                  onTap: widget.onTap == null && !isLike ? null : _handleTap,
                  onLongPress: widget.onLongPress,
                  child: widget.showCircle
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            // Flow : glass ~85 % (surfaceGlass). Photo simple : plus sombre.
                            color: widget.photoSimple
                                ? const Color(0xFF101820).withValues(alpha: 0.58)
                                : FunetColors.surfaceGlass,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: visuallyActive && !isLike
                                  ? const Color(0xFF19A9FF).withValues(alpha: 0.55)
                                  : isLike && _liked
                                      ? FunetColorRoles.likeActive
                                          .withValues(alpha: 0.45)
                                      : widget.photoSimple
                                          ? const Color(0xFFB9DFFF)
                                              .withValues(alpha: 0.22)
                                          : FunetColorRoles.reactionCircleBorder,
                              width: 0.9,
                            ),
                            boxShadow: widget.photoSimple
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 8,
                                      spreadRadius: 0,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: kind != null
                                ? FunetReactionGlyph.forReactionKind(
                                    kind,
                                    size: iconSize,
                                    active: isLike ? _liked : widget.active,
                                    color: iconColor,
                                    semanticLabel: widget.semanticLabel,
                                  )
                                : Icon(
                                    widget.icon,
                                    size: iconSize,
                                    color: iconColor,
                                  ),
                          ),
                        )
                      : Center(
                          child: kind != null
                              ? FunetReactionGlyph.forReactionKind(
                                  kind,
                                  size: iconSize,
                                  active: isLike ? _liked : widget.active,
                                  color: iconColor,
                                  semanticLabel: widget.semanticLabel,
                                )
                              : Icon(
                                  widget.icon,
                                  size: iconSize,
                                  color: iconColor,
                                ),
                        ),
                ),
              ),
            ),
            SizedBox(height: countGap),
            SizedBox(
              width: itemWidth,
              height: countSlot,
              child: hasCount
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        widget.count!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: countSize,
                          fontWeight: FontWeight.w600,
                          height: 1.0,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// RANGÉE HORIZONTALE — une seule ligne, cercles coplanaires
/// ============================================================

/// Ordre : Like · Commentaire · Partage · Télécharger · Plus.
/// Alignée à gauche sous le contenu (pas centrée sur l’écran).
class FunetHomeReactionRow extends StatelessWidget {
  const FunetHomeReactionRow({
    super.key,
    required this.scale,
    required this.items,
    this.photoSimple = false,
    this.leftInsetMeters = FunetHomeGeometry.reactionRowLeftInset,
    this.showCircle = true,
  });

  final double scale;
  final List<FunetHomeReaction> items;
  final bool photoSimple;
  final double leftInsetMeters;

  /// Cercles — défaut true. Home passe false.
  final bool showCircle;

  factory FunetHomeReactionRow.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    bool photoSimple = false,
    double leftInsetMeters = FunetHomeGeometry.reactionRowLeftInset,
    bool showCircle = true,
    Key? key,
  }) {
    final ordered = FunetReactionOrder.apply(actions)
        .where((a) => a.kind != ReactionKind.views)
        .toList();
    return FunetHomeReactionRow(
      key: key,
      scale: scale,
      photoSimple: photoSimple,
      leftInsetMeters: leftInsetMeters,
      showCircle: showCircle,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          ordered,
        ))
          FunetHomeReaction(
            icon: reaction.icon,
            count: reaction.count.isEmpty ? null : reaction.count,
            scale: scale,
            onTap: reaction.onPressed,
            onLongPress: reaction.onLongPress,
            active: reaction.isActive,
            kind: reaction.kind,
            semanticLabel: reaction.semanticLabel,
            photoSimple: photoSimple,
            showCircle: showCircle,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final gap = FunetHomeGeometry.reactionVerticalGap * scale;

    return Padding(
      padding: EdgeInsets.only(left: leftInsetMeters * scale),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            items[index],
            if (index != items.length - 1) SizedBox(width: gap),
          ],
        ],
      ),
    );
  }
}

/// ============================================================
/// COLONNE DES RÉACTIONS
/// ============================================================

class FunetHomeReactionColumn extends StatelessWidget {
  const FunetHomeReactionColumn({
    super.key,
    required this.scale,
    required this.publicationHeightMeters,
    required this.items,
    this.photoSimple = false,
    this.reactionSpaceMeters,
    this.showCircle = true,
  });

  final double scale;

  /// Hauteur du bloc média (mètres conceptuels).
  final double publicationHeightMeters;
  final List<FunetHomeReaction> items;

  /// Colonne PHOTO SIMPLE : métriques + alignement gauche (proche du média).
  final bool photoSimple;

  /// Largeur zone réactions (m). Défaut : forme courte [reactionSpace].
  final double? reactionSpaceMeters;

  /// Cercles — défaut true. Home passe false.
  final bool showCircle;

  /// Réutilise les [ReactionAction] existants — géométrie seule.
  factory FunetHomeReactionColumn.fromActions(
    List<ReactionAction> actions, {
    required double scale,
    required double publicationHeightMeters,
    bool photoSimple = false,
    double? reactionSpaceMeters,
    bool showCircle = true,
    Key? key,
  }) {
    return FunetHomeReactionColumn(
      key: key,
      scale: scale,
      publicationHeightMeters: publicationHeightMeters,
      photoSimple: photoSimple,
      reactionSpaceMeters: reactionSpaceMeters,
      showCircle: showCircle,
      items: [
        for (final reaction in FunetPublicationReactionMapper.fromActions(
          actions,
        ))
          FunetHomeReaction(
            icon: reaction.icon,
            count: reaction.count.isEmpty ? null : reaction.count,
            scale: scale,
            onTap: reaction.onPressed,
            onLongPress: reaction.onLongPress,
            active: reaction.isActive,
            kind: reaction.kind,
            semanticLabel: reaction.semanticLabel,
            photoSimple: photoSimple,
            showCircle: showCircle,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // PHOTO : zone selon format (courte 1,50 / moyenne 1,28), alignée à gauche.
    // Autres : colonne 1 m (compat vidéo via FunetHomeReaction).
    final widthMeters = photoSimple
        ? (reactionSpaceMeters ?? FunetHomeGeometry.reactionSpace)
        : 1.0;
    final gap = (photoSimple
            ? FunetHomeGeometry.photoReactionVerticalGap
            : FunetHomeGeometry.reactionVerticalGap) *
        scale;
    final heightPx = publicationHeightMeters * scale;
    // Légèrement plus bas qu’un centrage strict, sans translation fixe.
    final topInset = (heightPx * 0.12).clamp(12.0, heightPx * 0.22);

    final column = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment:
          photoSimple ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        SizedBox(height: topInset),
        for (var index = 0; index < items.length; index++) ...[
          items[index],
          if (index != items.length - 1) SizedBox(height: gap),
        ],
      ],
    );

    return SizedBox(
      width: widthMeters * scale,
      height: heightPx,
      // Photo moyenne (hauteur < courte) : évite l’overflow sans changer
      // l’ordre / les callbacks — scaleDown uniquement si nécessaire.
      child: photoSimple
          ? FittedBox(
              fit: BoxFit.scaleDown,
              // topLeft : conserve l’alignement près du média (pas de centrage).
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: widthMeters * scale,
                child: column,
              ),
            )
          : column,
    );
  }
}

/// ============================================================
/// PUBLICATION PHOTO — GÉOMÉTRIE COMMUNE (FORMES 1 · 2 · 3)
/// ============================================================

class FunetSinglePhotoGeometry extends StatelessWidget {
  const FunetSinglePhotoGeometry({
    super.key,
    required this.photo,
    required this.reactions,
    required this.type,
  });

  final Widget photo;
  final List<ReactionAction> reactions;
  final FunetPhotoDescriptionType type;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final scale = FunetHomeGeometry.scaleFor(availableWidth);
        final metrics = FunetHomeGeometry.metricsFor(type);
        final heightMeters = metrics.height;

        assert(
          metrics.isValid,
          'FUNET Home photo geometry is invalid for $type.',
        );

        final leftSpace = metrics.leftSpace * scale;
        final contentWidth = metrics.contentWidth * scale;
        final contentReactionGap = metrics.contentReactionGap * scale;
        final publicationHeight = heightMeters * scale;

        return SizedBox(
          width: availableWidth,
          height: publicationHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: leftSpace),
              SizedBox(
                width: contentWidth,
                height: publicationHeight,
                child: FunetSinglePhotoMediaFrame(
                  scale: scale,
                  cornerRadiusMeters: metrics.cornerRadius,
                  child: photo,
                ),
              ),
              SizedBox(width: contentReactionGap),
              FunetHomeReactionColumn.fromActions(
                reactions,
                scale: scale,
                publicationHeightMeters: heightMeters,
                photoSimple: true,
                reactionSpaceMeters: metrics.reactionSpace,
                showCircle: false,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Cadre photo unique — coins + bordure FUNET (Home · Découvrir).
class FunetSinglePhotoMediaFrame extends StatelessWidget {
  const FunetSinglePhotoMediaFrame({
    super.key,
    required this.scale,
    required this.child,
    this.cornerRadiusMeters = FunetHomeGeometry.photoCornerRadius,
  });

  final double scale;
  final Widget child;
  final double cornerRadiusMeters;

  @override
  Widget build(BuildContext context) {
    final radius = cornerRadiusMeters * scale;
    return DecoratedBox(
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
        child: child,
      ),
    );
  }
}

/// ============================================================
/// DÉCOUVRIR — PHOTO UNIQUE (centrée, plus large que Home)
/// ============================================================
///
/// Réactions : inchangées (barre Tendance sous le média).
/// Vidéos / Lives / multi-photos : hors périmètre.
class FunetDiscoverSinglePhotoGeometry extends StatelessWidget {
  const FunetDiscoverSinglePhotoGeometry({
    super.key,
    required this.photo,
  });

  final Widget photo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final scale = FunetHomeGeometry.scaleFor(availableWidth);
        final side = FunetHomeGeometry.discoverSideSpace * scale;
        final contentWidth = FunetHomeGeometry.discoverContentWidth * scale;
        final height =
            FunetHomeGeometry.discoverPhotoPublicationHeight * scale;

        assert(
          FunetHomeGeometry.validateDiscoverGeometry(),
          'FUNET Discover single-photo geometry is invalid.',
        );

        return SizedBox(
          width: availableWidth,
          height: height,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: SizedBox(
              width: contentWidth,
              height: height,
              child: FunetSinglePhotoMediaFrame(
                scale: scale,
                cornerRadiusMeters:
                    FunetHomeGeometry.discoverPhotoCornerRadius,
                child: photo,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Forme 1 — alias de [FunetSinglePhotoGeometry] (hauteur 8 m).
class FunetSinglePhotoShortDescription extends StatelessWidget {
  const FunetSinglePhotoShortDescription({
    super.key,
    required this.photo,
    required this.reactions,
  });

  final Widget photo;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return FunetSinglePhotoGeometry(
      photo: photo,
      reactions: reactions,
      type: FunetPhotoDescriptionType.short,
    );
  }
}
