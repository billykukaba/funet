import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';
import 'package:funet/core/widgets/funet_reaction_icon.dart';
import 'package:funet/core/widgets/reactions/funet_comment_icon.dart';
import 'package:funet/core/widgets/reactions/funet_like_icon.dart';
import 'package:funet/core/widgets/reactions/funet_more_icon.dart';
import 'package:funet/core/widgets/reactions/funet_share_icon.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

export 'package:funet/core/icons/funet_reaction_glyph_tokens.dart'
    show FunetReactionGlyphKind, FunetReactionGlyphTokens;

/// Façade unique — Home / Flow / Tendance (le conteneur gère les cercles).
///
/// J'aime : [FunetLikeIcon] · Commentaire : [FunetCommentIcon] ·
/// Partage : [FunetShareIcon] · Plus : [FunetMoreIcon].
/// Autres : [FunetReactionIcon].
class FunetReactionGlyph extends StatelessWidget {
  const FunetReactionGlyph({
    super.key,
    required this.kind,
    this.size = FunetReactionGlyphTokens.displaySize,
    this.active = false,
    this.color,
    this.semanticLabel,
  });

  factory FunetReactionGlyph.forType(
    FunetReactionType type, {
    Key? key,
    double size = FunetReactionGlyphTokens.displaySize,
    bool active = false,
    Color? color,
    String? semanticLabel,
  }) {
    return FunetReactionGlyph(
      key: key,
      kind: FunetReactionCatalog.glyphKindFor(type),
      size: size,
      active: active,
      color: color,
      semanticLabel: semanticLabel,
    );
  }

  factory FunetReactionGlyph.forReactionKind(
    ReactionKind kind, {
    Key? key,
    double size = FunetReactionGlyphTokens.displaySize,
    bool active = false,
    Color? color,
    String? semanticLabel,
  }) {
    return FunetReactionGlyph(
      key: key,
      kind: FunetReactionCatalog.glyphKindForReaction(kind),
      size: size,
      active: active,
      color: color,
      semanticLabel: semanticLabel,
    );
  }

  final FunetReactionGlyphKind kind;
  final double size;
  final bool active;
  final Color? color;
  final String? semanticLabel;

  Color _resolveColor(BuildContext context) {
    if (color != null) return color!;
    if (kind == FunetReactionGlyphKind.like && active) {
      return FunetReactionGlyphTokens.likeActive;
    }
    if (active) return FunetReactionGlyphTokens.activeNeutral(context);
    return FunetReactionGlyphTokens.inactiveColor(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = _resolveColor(context);
    final key = ValueKey('funet-reaction-glyph-${kind.name}');

    // Étape 1 — J'aime.
    if (kind == FunetReactionGlyphKind.like) {
      return Semantics(
        label: semanticLabel ?? kind.name,
        child: FunetLikeIcon(
          key: key,
          isActive: active,
          size: size,
          color: c,
          activeColor: c,
        ),
      );
    }

    // Étape 2 — Commentaire (pas de cercle ; fill actif seulement si demandé).
    if (kind == FunetReactionGlyphKind.comment) {
      return Semantics(
        label: semanticLabel ?? kind.name,
        child: FunetCommentIcon(
          key: key,
          size: size,
          color: c,
          isActive: active,
          activeColor: active ? c : null,
        ),
      );
    }

    // Étape 3 — Partage (pictogramme seul ; cercle Flow = parent).
    if (kind == FunetReactionGlyphKind.share) {
      return Semantics(
        label: semanticLabel ?? kind.name,
        child: FunetShareIcon(
          key: key,
          size: size,
          color: c,
        ),
      );
    }

    // Étape 4 — Plus (pictogramme seul ; cercle Flow = parent).
    if (kind == FunetReactionGlyphKind.more) {
      return Semantics(
        label: semanticLabel ?? kind.name,
        child: FunetMoreIcon(
          key: key,
          size: size,
          color: c,
        ),
      );
    }

    final fill = active && kind == FunetReactionGlyphKind.bookmark;

    return Semantics(
      label: semanticLabel ?? kind.name,
      child: FunetReactionIcon.fromGlyphKind(
        kind,
        key: key,
        size: size,
        color: c,
        filled: fill,
      ),
    );
  }
}
