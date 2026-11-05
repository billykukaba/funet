import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

/// ============================================================
/// FUNET — CATALOGUE CENTRAL DES RÉACTIONS
/// ============================================================
///
/// Ordre officiel unique :
/// Like → Commentaire → Partage → Télécharger
///
/// L'icône « enregistrer » (bookmark) = action Télécharger.
/// Dessin : [FunetReactionGlyph] → [FunetReactionIcon] (pictogrammes).
/// ============================================================

enum FunetReactionType {
  like,
  comment,
  share,
  download,
}

class FunetReactionSpec {
  const FunetReactionSpec({
    required this.type,
    required this.glyphKind,
    required this.legacyIcon,
    this.legacyActiveIcon,
  });

  final FunetReactionType type;
  final FunetReactionGlyphKind glyphKind;

  /// Conservé pour APIs / tests historiques — le rendu UI utilise [glyphKind].
  final IconData legacyIcon;
  final IconData? legacyActiveIcon;

  IconData iconFor({required bool active}) =>
      active && legacyActiveIcon != null ? legacyActiveIcon! : legacyIcon;
}

/// Catalogue unique — ne pas réécrire l’ordre ailleurs.
abstract final class FunetReactionCatalog {
  /// Référence visuelle FUNET : cœur · bulle · partage · signet.
  static const List<FunetReactionSpec> ordered = [
    FunetReactionSpec(
      type: FunetReactionType.like,
      glyphKind: FunetReactionGlyphKind.like,
      legacyIcon: Icons.favorite_border_rounded,
      legacyActiveIcon: Icons.favorite_rounded,
    ),
    FunetReactionSpec(
      type: FunetReactionType.comment,
      glyphKind: FunetReactionGlyphKind.comment,
      legacyIcon: Icons.chat_bubble_outline_rounded,
    ),
    FunetReactionSpec(
      type: FunetReactionType.share,
      glyphKind: FunetReactionGlyphKind.share,
      legacyIcon: Icons.send_outlined,
    ),
    FunetReactionSpec(
      type: FunetReactionType.download,
      glyphKind: FunetReactionGlyphKind.bookmark,
      legacyIcon: Icons.bookmark_border_rounded,
      legacyActiveIcon: Icons.bookmark_rounded,
    ),
  ];

  static FunetReactionSpec specFor(FunetReactionType type) {
    for (final spec in ordered) {
      if (spec.type == type) return spec;
    }
    return ordered.first;
  }

  static FunetReactionGlyphKind glyphKindFor(FunetReactionType type) =>
      specFor(type).glyphKind;

  static FunetReactionGlyphKind glyphKindForReaction(ReactionKind kind) {
    switch (kind) {
      case ReactionKind.like:
        return FunetReactionGlyphKind.like;
      case ReactionKind.comment:
        return FunetReactionGlyphKind.comment;
      case ReactionKind.share:
        return FunetReactionGlyphKind.share;
      case ReactionKind.download:
      case ReactionKind.favorite:
        return FunetReactionGlyphKind.bookmark;
      case ReactionKind.more:
        return FunetReactionGlyphKind.more;
      case ReactionKind.views:
        return FunetReactionGlyphKind.more;
    }
  }

  /// Legacy Material — préférer [FunetReactionGlyph] pour le rendu.
  static IconData iconFor(
    FunetReactionType type, {
    bool active = false,
  }) =>
      specFor(type).iconFor(active: active);
}
