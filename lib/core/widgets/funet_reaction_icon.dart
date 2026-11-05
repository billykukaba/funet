import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';

/// Pictogrammes du set de réactions (dessin uniquement).
///
/// Distinct de [FunetReactionType] du catalogue métier
/// (`like` / `comment` / `share` / `download`).
/// Correspondance : `download` → [bookmark] ; `more` → [more].
enum FunetReactionIconType {
  like,
  comment,
  share,
  bookmark,
  more,
}

/// Icônes officielles des réactions FUNET — pictogramme seul.
///
/// La position, le cercle extérieur et le compteur restent gérés
/// par [FunetReactionGlyph] / rails / boutons qui encapsulent ce widget.
class FunetReactionIcon extends StatelessWidget {
  const FunetReactionIcon({
    super.key,
    required this.type,
    this.size = FunetReactionGlyphGeometry.canvas,
    this.color,
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
    this.filled = false,
  });

  /// Depuis le kind de glyphe partagé (Home / Flow / Tendance).
  factory FunetReactionIcon.fromGlyphKind(
    FunetReactionGlyphKind kind, {
    Key? key,
    double size = FunetReactionGlyphGeometry.canvas,
    Color? color,
    double strokeWidth = FunetReactionGlyphGeometry.stroke,
    bool filled = false,
  }) {
    return FunetReactionIcon(
      key: key,
      type: FunetReactionIconTypeX.fromGlyphKind(kind),
      size: size,
      color: color,
      strokeWidth: strokeWidth,
      filled: filled,
    );
  }

  /// Depuis le type catalogue (`download` → bookmark).
  factory FunetReactionIcon.fromCatalogType(
    FunetReactionType type, {
    Key? key,
    double size = FunetReactionGlyphGeometry.canvas,
    Color? color,
    double strokeWidth = FunetReactionGlyphGeometry.stroke,
    bool filled = false,
  }) {
    return FunetReactionIcon(
      key: key,
      type: FunetReactionIconTypeX.fromCatalogType(type),
      size: size,
      color: color,
      strokeWidth: strokeWidth,
      filled: filled,
    );
  }

  final FunetReactionIconType type;
  final double size;
  final Color? color;
  final double strokeWidth;

  /// Remplissage (ex. like actif). N’affecte pas les autres types.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: FunetReactionIconPainter(
          type: type,
          color: effectiveColor,
          strokeWidth: strokeWidth,
          filled: filled,
        ),
      ),
    );
  }
}

/// Correspondances rétrocompatibles vers [FunetReactionIconType].
abstract final class FunetReactionIconTypeX {
  static FunetReactionIconType fromGlyphKind(FunetReactionGlyphKind kind) {
    return switch (kind) {
      FunetReactionGlyphKind.like => FunetReactionIconType.like,
      FunetReactionGlyphKind.comment => FunetReactionIconType.comment,
      FunetReactionGlyphKind.share => FunetReactionIconType.share,
      FunetReactionGlyphKind.bookmark => FunetReactionIconType.bookmark,
      FunetReactionGlyphKind.more => FunetReactionIconType.more,
    };
  }

  static FunetReactionIconType fromCatalogType(FunetReactionType type) {
    return switch (type) {
      FunetReactionType.like => FunetReactionIconType.like,
      FunetReactionType.comment => FunetReactionIconType.comment,
      FunetReactionType.share => FunetReactionIconType.share,
      FunetReactionType.download => FunetReactionIconType.bookmark,
    };
  }
}

/// Painter public (tests / CustomPaint direct).
class FunetReactionIconPainter extends CustomPainter {
  const FunetReactionIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
    this.filled = false,
  });

  final FunetReactionIconType type;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case FunetReactionIconType.like:
        FunetReactionGlyphGeometry.drawLike(
          canvas,
          size,
          color: color,
          filled: filled,
          strokeWidth: strokeWidth,
        );
      case FunetReactionIconType.comment:
        FunetReactionGlyphGeometry.drawComment(
          canvas,
          size,
          color: color,
          filled: filled,
          strokeWidth: strokeWidth,
        );
      case FunetReactionIconType.share:
        FunetReactionGlyphGeometry.drawShare(
          canvas,
          size,
          color: color,
          strokeWidth: strokeWidth,
        );
      case FunetReactionIconType.bookmark:
        FunetReactionGlyphGeometry.drawBookmark(
          canvas,
          size,
          color: color,
          filled: filled,
          strokeWidth: strokeWidth,
        );
      case FunetReactionIconType.more:
        FunetReactionGlyphGeometry.drawMore(canvas, size, color: color);
    }
  }

  @override
  bool shouldRepaint(covariant FunetReactionIconPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.filled != filled;
  }
}
