import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_reaction_glyph_geometry.dart';

/// Icône J'aime officielle de FUNET.
///
/// Dessine uniquement le cœur (contour au repos, dégradé rempli actif).
/// Le bouton, le compteur et le cercle Flow restent aux parents.
class FunetLikeIcon extends StatelessWidget {
  const FunetLikeIcon({
    super.key,
    required this.isActive,
    this.size = FunetReactionGlyphGeometry.canvas,
    this.color,
    this.activeColor = const Color(0xFFFF3B5C),
    this.strokeWidth = FunetReactionGlyphGeometry.stroke,
  });

  /// Indique si la réaction J'aime est active.
  final bool isActive;

  /// Dimensions du pictogramme, sans cercle extérieur.
  final double size;

  /// Couleur du cœur inactif.
  /// Si elle est absente, la couleur du thème est utilisée.
  final Color? color;

  /// Couleur du cœur actif.
  final Color activeColor;

  /// Épaisseur du contour, en unités de la grille 24.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final Color effectiveColor = isActive
        ? activeColor
        : color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: FunetLikeIconPainter(
          color: effectiveColor,
          strokeWidth: strokeWidth,
          isActive: isActive,
        ),
      ),
    );
  }
}

/// Painter public pour les tests ciblés.
class FunetLikeIconPainter extends CustomPainter {
  const FunetLikeIconPainter({
    required this.color,
    required this.strokeWidth,
    required this.isActive,
  });

  final Color color;
  final double strokeWidth;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    FunetReactionGlyphGeometry.drawLike(
      canvas,
      size,
      color: color,
      filled: isActive,
      strokeWidth: strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant FunetLikeIconPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.isActive != isActive;
  }
}
