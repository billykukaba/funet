import 'package:flutter/material.dart';

/// ============================================================
/// FUNET — FUSION PHOTOS — HOME
/// ============================================================
///
/// Téléphone = 8,00 m
///
/// Cadre inset (respiration discrète) :
///   inset G/D = 0,28 / 0,28
///   média     = 7,44 × 7,44  (ratio 1:1)
///
/// Grille Home (≥ 5 photos) — exactement 5 visibles :
///   COLONNE GAUCHE ≈ 50 % : 2 photos
///   COLONNE DROITE ≈ 50 % : 3 photos
///
/// Badge +N : N = total − 5 (si total > 5), cellule bas-droite.
/// Séparations = fond feed (Theme), jamais trait clair.
/// ============================================================

class FunetFusionGeometry {
  static const double phoneWidth = 8.0;

  static const double leftInset = 0.28;
  static const double rightMargin = 0.28;
  static const double mediaWidth = 7.44;
  static const double mediaHeight = 7.44;

  /// ratioFusion = mediaWidth / mediaHeight
  static const double ratio = mediaWidth / mediaHeight;

  /// Coins extérieurs — visibles, premium.
  static const double cornerRadius = 0.30;

  /// Séparateur interne (mètres).
  static const double separator = 0.05;

  /// Compat : ancien nom (px) — préférer [separatorFor].
  static const double photoSeparator = 1.0;

  static const double columnRatio = 0.50;

  /// Photos réellement affichées dans la grille Home dès que total ≥ 5.
  static const int maxVisiblePhotos = 5;

  static int visiblePhotoCount(int totalPhotos) {
    if (totalPhotos <= 0) return 0;
    if (totalPhotos < maxVisiblePhotos) return totalPhotos;
    return maxVisiblePhotos;
  }

  /// N du badge +N. Zéro si total ≤ 5.
  static int hiddenPhotoCount(int totalPhotos) {
    if (totalPhotos <= maxVisiblePhotos) return 0;
    return totalPhotos - maxVisiblePhotos;
  }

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

  static bool validateGeometry() {
    const total = leftInset + mediaWidth + rightMargin;
    return (total - phoneWidth).abs() < 1e-9 &&
        (mediaWidth - mediaHeight).abs() < 1e-9 &&
        (ratio - 1.0).abs() < 1e-9 &&
        maxVisiblePhotos == 5;
  }
}

/// Gutter entre cellules — révèle le fond feed FUNET.
///
/// Placer dans un [Row]/[Column] avec `crossAxisAlignment: stretch`.
///
/// - [color] null → [ThemeData.scaffoldBackgroundColor]
/// - [Colors.transparent] → aucun fill (le fond réel du feed apparaît,
///   y compris dégradé [FunetBackgroundLayer])
class FunetPhotoGridGap extends StatelessWidget {
  const FunetPhotoGridGap({
    super.key,
    required this.size,
    this.axis = Axis.horizontal,
    this.color,
  });

  final double size;
  final Axis axis;

  /// Si null → [ThemeData.scaffoldBackgroundColor].
  /// Utiliser [Colors.transparent] pour révéler le fond feed réel.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final gapColor =
        color ?? Theme.of(context).scaffoldBackgroundColor;
    // Transparent : SizedBox seul (pas de ColoredBox opaque).
    if (gapColor.a == 0) {
      return SizedBox(
        width: axis == Axis.horizontal ? size : null,
        height: axis == Axis.vertical ? size : null,
      );
    }
    return SizedBox(
      width: axis == Axis.horizontal ? size : null,
      height: axis == Axis.vertical ? size : null,
      child: ColoredBox(color: gapColor),
    );
  }
}

/// ============================================================
/// COINS DES SÉPARATIONS — clip par cellule (position)
/// ============================================================
///
/// Le cadre extérieur reste clipé par le [ClipRRect] parent.
/// Chaque cellule arrondit aussi les coins qui touchent une
/// séparation, pour que les interstices aient des jonctions
/// propres (sans changer largeur / hauteur / gaps).
///
/// [outer] = rayon extérieur existant ([cornerRadius]).
/// [inner] = rayon le long des séparations (même valeur par défaut
/// pour rester cohérent avec les coins extérieurs).
class FunetPhotoGridCellRadii {
  FunetPhotoGridCellRadii._();

  static Radius _r(double v) => Radius.circular(v);

  /// 2 photos côte à côte — cellule gauche.
  static BorderRadius twoLeft(double outer, double inner) => BorderRadius.only(
        topLeft: _r(outer),
        bottomLeft: _r(outer),
        topRight: _r(inner),
        bottomRight: _r(inner),
      );

  /// 2 photos — cellule droite.
  static BorderRadius twoRight(double outer, double inner) => BorderRadius.only(
        topRight: _r(outer),
        bottomRight: _r(outer),
        topLeft: _r(inner),
        bottomLeft: _r(inner),
      );

  /// 3 photos — grande cellule gauche.
  static BorderRadius threeLeft(double outer, double inner) =>
      twoLeft(outer, inner);

  /// 3 photos — haut droite.
  static BorderRadius threeRightTop(double outer, double inner) =>
      BorderRadius.only(
        topRight: _r(outer),
        topLeft: _r(inner),
        bottomLeft: _r(inner),
        bottomRight: _r(inner),
      );

  /// 3 photos — bas droite.
  static BorderRadius threeRightBottom(double outer, double inner) =>
      BorderRadius.only(
        bottomRight: _r(outer),
        topLeft: _r(inner),
        topRight: _r(inner),
        bottomLeft: _r(inner),
      );

  /// 4 photos 2×2.
  static BorderRadius fourTopLeft(double outer, double inner) =>
      BorderRadius.only(
        topLeft: _r(outer),
        topRight: _r(inner),
        bottomLeft: _r(inner),
        bottomRight: _r(inner),
      );

  static BorderRadius fourTopRight(double outer, double inner) =>
      BorderRadius.only(
        topRight: _r(outer),
        topLeft: _r(inner),
        bottomLeft: _r(inner),
        bottomRight: _r(inner),
      );

  static BorderRadius fourBottomLeft(double outer, double inner) =>
      BorderRadius.only(
        bottomLeft: _r(outer),
        topLeft: _r(inner),
        topRight: _r(inner),
        bottomRight: _r(inner),
      );

  static BorderRadius fourBottomRight(double outer, double inner) =>
      BorderRadius.only(
        bottomRight: _r(outer),
        topLeft: _r(inner),
        topRight: _r(inner),
        bottomLeft: _r(inner),
      );

  /// 5 photos — colonne gauche 2 / droite 3.
  static BorderRadius fiveLeftTop(double outer, double inner) =>
      fourTopLeft(outer, inner);

  static BorderRadius fiveLeftBottom(double outer, double inner) =>
      fourBottomLeft(outer, inner);

  static BorderRadius fiveRightTop(double outer, double inner) =>
      threeRightTop(outer, inner);

  static BorderRadius fiveRightMid(double outer, double inner) =>
      BorderRadius.all(_r(inner));

  static BorderRadius fiveRightBottom(double outer, double inner) =>
      threeRightBottom(outer, inner);
}

/// Clip une cellule de grille multi-photo selon sa [borderRadius] de position.
class FunetPhotoGridCellClip extends StatelessWidget {
  const FunetPhotoGridCellClip({
    super.key,
    required this.borderRadius,
    required this.child,
  });

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
}

/// ============================================================
/// BADGE +N — overlay discret, premium
/// ============================================================

class FunetFusionOverflowBadge extends StatelessWidget {
  const FunetFusionOverflowBadge({
    super.key,
    required this.hiddenCount,
  });

  final int hiddenCount;

  @override
  Widget build(BuildContext context) {
    if (hiddenCount <= 0) return const SizedBox.shrink();

    return Center(
      child: Text(
        '+$hiddenCount',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.96),
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          shadows: const [
            Shadow(
              color: Color(0x99000000),
              blurRadius: 8,
              offset: Offset(0, 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================================
/// 5 PHOTOS — grille 2 | 3 (gauche 2, droite 3)
/// ============================================================
///
/// Ordre des cellules :
///   gauche haut  → photos[0]
///   gauche bas   → photos[1]
///   droite haut  → photos[2]
///   droite mid   → photos[3]
///   droite bas   → photos[4]  (+ badge si hiddenCount > 0)
/// ============================================================

class FunetFivePhotoFusion extends StatelessWidget {
  const FunetFivePhotoFusion({
    super.key,
    required this.photos,
    this.hiddenCount = 0,
  }) : assert(photos.length == 5);

  final List<Widget> photos;
  final int hiddenCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final sep = FunetFusionGeometry.separatorFor(width);
        final colW = (width - sep) / 2;
        final leftCellH = (height - sep) / 2;
        final rightCellH = (height - sep * 2) / 3;
        final outer = FunetFusionGeometry.cornerRadiusFor(width);
        final radii = <BorderRadius>[
          FunetPhotoGridCellRadii.fiveLeftTop(outer, outer),
          FunetPhotoGridCellRadii.fiveLeftBottom(outer, outer),
          FunetPhotoGridCellRadii.fiveRightTop(outer, outer),
          FunetPhotoGridCellRadii.fiveRightMid(outer, outer),
          FunetPhotoGridCellRadii.fiveRightBottom(outer, outer),
        ];

        Widget cell(
          int index, {
          required double cellHeight,
          required bool withBadge,
        }) {
          final child = photos[index];
          final content = withBadge && hiddenCount > 0
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0x66000000)),
                    ),
                    FunetFusionOverflowBadge(hiddenCount: hiddenCount),
                  ],
                )
              : child;

          return SizedBox(
            width: colW,
            height: cellHeight,
            child: FunetPhotoGridCellClip(
              borderRadius: radii[index],
              child: content,
            ),
          );
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(outer),
          child: SizedBox(
            width: width,
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: colW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cell(0, cellHeight: leftCellH, withBadge: false),
                      FunetPhotoGridGap(size: sep, axis: Axis.vertical),
                      cell(1, cellHeight: leftCellH, withBadge: false),
                    ],
                  ),
                ),
                FunetPhotoGridGap(size: sep),
                SizedBox(
                  width: colW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      cell(2, cellHeight: rightCellH, withBadge: false),
                      FunetPhotoGridGap(size: sep, axis: Axis.vertical),
                      cell(3, cellHeight: rightCellH, withBadge: false),
                      FunetPhotoGridGap(size: sep, axis: Axis.vertical),
                      cell(4, cellHeight: rightCellH, withBadge: true),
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
/// MÉDIA FUSION PHOTOS — routage ≥ 5
/// ============================================================

class FunetFusionPhotosMedia extends StatelessWidget {
  const FunetFusionPhotosMedia({
    super.key,
    required this.imageUrls,
    this.onPhotoTap,
  });

  final List<String> imageUrls;
  final ValueChanged<int>? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    final total = imageUrls.length;
    assert(total >= 5, 'Fusion Photos Home 5+ commence à 5 photos.');

    final visible = FunetFusionGeometry.visiblePhotoCount(total);
    final hidden = FunetFusionGeometry.hiddenPhotoCount(total);

    Widget tile(int index) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPhotoTap == null ? null : () => onPhotoTap!(index),
        child: ColoredBox(
          color: const Color(0xFF0A1120),
          child: Image.network(
            imageUrls[index],
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(color: Color(0xFF1A2332));
            },
          ),
        ),
      );
    }

    return FunetFivePhotoFusion(
      hiddenCount: hidden,
      photos: [for (var i = 0; i < visible; i++) tile(i)],
    );
  }
}
