import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/favorite_reaction_button.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// ===============================================================
/// FUNET — PUBLICATION REACTION RAIL
/// ===============================================================
///
/// Réactions verticales premium utilisées par :
/// - Home ([showCircle] = false)
/// - Flow / autres ([showCircle] = true, défaut)
///
/// NE PAS utiliser dans Tendances.
///
/// Le composant ne contient aucune logique métier.
/// Les callbacks sont fournis par la publication existante.
///
/// Géométrie de référence :
/// - cercle : 46 px (si [showCircle])
/// - icône : 23–24 px
/// - compteur : 13 px
/// - espacement vertical : 16 px
/// ===============================================================
class FunetPublicationReactionRail extends StatelessWidget {
  const FunetPublicationReactionRail({
    super.key,
    required this.reactions,
    this.topSpacing = 24.0,
    this.verticalSpacing = 16.0,
    this.circleSize = 46.0,
    this.iconSize = 24.0,
    this.counterFontSize = 13.0,
    this.showCircle = true,
  });

  /// Construit le rail depuis les [ReactionAction] existants (callbacks réutilisés).
  factory FunetPublicationReactionRail.fromActions(
    List<ReactionAction> actions, {
    Key? key,
    double topSpacing = 24.0,
    double verticalSpacing = 16.0,
    double circleSize = 46.0,
    double iconSize = 24.0,
    double counterFontSize = 13.0,
    bool showCircle = true,
  }) {
    return FunetPublicationReactionRail(
      key: key,
      topSpacing: topSpacing,
      verticalSpacing: verticalSpacing,
      circleSize: circleSize,
      iconSize: iconSize,
      counterFontSize: counterFontSize,
      showCircle: showCircle,
      reactions: FunetPublicationReactionMapper.fromActions(actions),
    );
  }

  final List<FunetPublicationReaction> reactions;

  /// Distance entre le haut du média et le premier bouton.
  final double topSpacing;

  /// Distance verticale entre deux groupes réaction + compteur.
  final double verticalSpacing;

  /// Diamètre exact du cercle / hit-target.
  final double circleSize;

  /// Taille de l'icône.
  final double iconSize;

  /// Taille du compteur.
  final double counterFontSize;

  /// Cercles décoratifs — défaut true (Flow). Home passe false.
  final bool showCircle;

  /// Largeur réservée à la colonne (Home / Flow).
  static double reservedWidth([double? parentWidth]) {
    // Cercle 46 + marge compteur.
    if (parentWidth != null && parentWidth < 360) return 52;
    return 54;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primary = colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < reactions.length; index++) ...[
            _FunetReactionItem(
              reaction: reactions[index],
              circleSize: circleSize,
              iconSize: iconSize,
              counterFontSize: counterFontSize,
              primaryColor: primary,
              showCircle: showCircle,
            ),
            if (index != reactions.length - 1)
              SizedBox(height: verticalSpacing),
          ],
        ],
      ),
    );
  }
}

/// ===============================================================
/// REACTION MODEL
/// ===============================================================

class FunetPublicationReaction {
  const FunetPublicationReaction({
    required this.icon,
    required this.count,
    required this.onPressed,
    this.onLongPress,
    this.kind,
    this.isActive = false,
    this.semanticLabel,
  });

  final IconData icon;
  final String count;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final ReactionKind? kind;
  final bool isActive;
  final String? semanticLabel;
}

/// Mappe les [ReactionAction] métier vers le modèle visuel (sans logique).
abstract final class FunetPublicationReactionMapper {
  static List<FunetPublicationReaction> fromActions(
    List<ReactionAction> actions,
  ) {
    return [
      for (final action in actions)
        FunetPublicationReaction(
          icon: action.resolvedIcon,
          count: action.kind == ReactionKind.more
              ? ''
              : _formatCount(action.label),
          kind: action.kind,
          isActive: false,
          semanticLabel: _labelFor(action),
          onPressed: () {
            action.onTap?.call();
          },
          onLongPress: action.onLongPress,
        ),
    ];
  }

  static String _formatCount(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains(RegExp(r'[A-Za-z]'))) return trimmed;
    final value = int.tryParse(trimmed.replaceAll(RegExp(r'[^0-9]'), ''));
    if (value == null) return trimmed;
    if (value >= 1000000) return '${_compactUnit(value / 1000000)} M';
    if (value >= 1000) return '${_compactUnit(value / 1000)} K';
    return value.toString();
  }

  static String _compactUnit(double n) {
    final text = n.toStringAsFixed(1).replaceAll('.', ',');
    return text.endsWith(',0') ? text.substring(0, text.length - 2) : text;
  }

  static String _labelFor(ReactionAction action) {
    switch (action.kind) {
      case ReactionKind.like:
        return 'J’aime';
      case ReactionKind.favorite:
        return 'Favori';
      case ReactionKind.comment:
        return 'Commentaires';
      case ReactionKind.share:
        return 'Partager';
      case ReactionKind.download:
        return 'Télécharger';
      case ReactionKind.views:
        return 'Vues';
      case ReactionKind.more:
        return 'Plus d’options';
    }
  }
}

/// ===============================================================
/// REACTION ITEM
/// ===============================================================

class _FunetReactionItem extends StatefulWidget {
  const _FunetReactionItem({
    required this.reaction,
    required this.circleSize,
    required this.iconSize,
    required this.counterFontSize,
    required this.primaryColor,
    required this.showCircle,
  });

  final FunetPublicationReaction reaction;
  final double circleSize;
  final double iconSize;
  final double counterFontSize;
  final Color primaryColor;
  final bool showCircle;

  @override
  State<_FunetReactionItem> createState() => _FunetReactionItemState();
}

class _FunetReactionItemState extends State<_FunetReactionItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<Offset> _nudge;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_controller);

    final isShare = widget.reaction.kind == ReactionKind.share;
    _nudge = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(
          begin: Offset.zero,
          end: Offset(isShare ? 2.0 : 0, -2.0),
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: Offset(isShare ? 2.0 : 0, -2.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playFeedback() {
    if (!mounted) return;
    if (FunetMotion.reduce(context)) return;
    _controller.forward(from: 0);
  }

  void _handlePressed() {
    // Action immédiatement — l’animation ne retarde jamais le callback.
    widget.reaction.onPressed();
    _playFeedback();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.reaction.kind;
    final isActive = widget.reaction.isActive;

    // Dans un cercle, laisser de la marge (bordure) pour éviter l’overflow.
    final toggleSize =
        widget.showCircle ? widget.circleSize - 4 : widget.circleSize;

    Widget iconChild;
    if (kind == ReactionKind.like) {
      iconChild = LikeReactionButton(
        size: toggleSize,
        iconSize: widget.iconSize,
        compact: true,
        onLiked: widget.reaction.onPressed,
        onHoldLikers: widget.reaction.onLongPress,
      );
    } else if (kind == ReactionKind.favorite) {
      iconChild = FavoriteReactionButton(
        size: toggleSize,
        compact: true,
        onFavorited: widget.reaction.onPressed,
      );
    } else {
      final iconColor =
          isActive ? widget.primaryColor : FunetColors.textPrimary;
      iconChild = AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.translate(
            offset: _nudge.value,
            child: Transform.scale(
              scale: _scale.value,
              child: child,
            ),
          );
        },
        child: FunetReactionGlyph.forReactionKind(
          kind ?? ReactionKind.comment,
          size: widget.iconSize,
          active: isActive,
          color: iconColor,
          semanticLabel: widget.reaction.semanticLabel,
        ),
      );
    }

    final hit = SizedBox(
      width: widget.circleSize,
      height: widget.circleSize,
      child: widget.showCircle
          ? Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              child: Ink(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? widget.primaryColor.withValues(alpha: 0.18)
                      : FunetColors.surfaceGlass,
                  border: Border.all(
                    color: isActive
                        ? widget.primaryColor.withValues(alpha: 0.72)
                        : FunetColors.borderStrong.withValues(alpha: 0.4),
                    width: 0.9,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 8,
                      spreadRadius: 0,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: kind == ReactionKind.like ||
                        kind == ReactionKind.favorite
                    ? Center(child: iconChild)
                    : InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _handlePressed,
                        onLongPress: widget.reaction.onLongPress,
                        splashColor:
                            widget.primaryColor.withValues(alpha: 0.12),
                        highlightColor:
                            widget.primaryColor.withValues(alpha: 0.07),
                        child: Center(child: iconChild),
                      ),
              ),
            )
          : kind == ReactionKind.like || kind == ReactionKind.favorite
              ? Center(child: iconChild)
              : Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _handlePressed,
                    onLongPress: widget.reaction.onLongPress,
                    splashColor: widget.primaryColor.withValues(alpha: 0.12),
                    highlightColor:
                        widget.primaryColor.withValues(alpha: 0.07),
                    child: Center(child: iconChild),
                  ),
                ),
    );

    return Semantics(
      button: true,
      label: widget.reaction.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          hit,
          const SizedBox(height: 3),
          Text(
            widget.reaction.count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive
                  ? widget.primaryColor
                  : (kind == ReactionKind.like
                      ? FunetColorRoles.textSecondary
                      : const Color(0xFFE2EAF0)),
              fontSize: widget.counterFontSize,
              fontWeight: FontWeight.w500,
              height: 1.0,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}
