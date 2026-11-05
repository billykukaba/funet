import 'dart:math' as math;
import 'dart:ui';

/// Positionnement adaptatif de la signature (bas-droite) selon le format.
abstract final class FunetSignatureOverlayLayout {
  FunetSignatureOverlayLayout._();

  /// Calcule la géométrie de l’overlay pour une taille média donnée.
  static FunetSignatureOverlayGeometry forVideoSize(Size videoSize) {
    final w = videoSize.width;
    final h = videoSize.height;
    if (w <= 0 || h <= 0) {
      throw ArgumentError('videoSize must be positive');
    }

    final shortest = w < h ? w : h;
    final aspect = w / h;

    // Signature ~14–18 % de la largeur selon le format.
    final widthFraction = aspect < 0.8
        ? 0.34 // vertical 9:16 — un peu plus large relative
        : (aspect > 1.3 ? 0.22 : 0.28); // horizontal / carré

    // Sur petits médias, éviter clamp(min,max) invalide (min > max).
    final maxSigW = math.max(2.0, w * 0.42);
    final minSigW = math.min(72.0, maxSigW);
    final signatureWidth =
        (w * widthFraction).clamp(minSigW, maxSigW).toDouble();
    final signatureHeight = signatureWidth / 3.55;

    final maxMargin = math.max(1.0, shortest * 0.12);
    final margin = (shortest * 0.035).clamp(
      math.min(10.0, maxMargin),
      math.min(36.0, maxMargin),
    ).toDouble();

    // Taille lisible dans le fichier final (~2.4–3.2 % du côté court).
    final readableMin = (shortest * 0.024).clamp(11.0, 28.0);
    final readableMax = (shortest * 0.038).clamp(readableMin, 42.0);
    final fromSig = signatureHeight * 0.36;
    final creatorFont = fromSig.clamp(readableMin, readableMax).toDouble();

    final maxGap = math.max(1.0, signatureHeight * 0.5);
    final creatorGap = (signatureHeight * 0.22)
        .clamp(math.min(4.0, maxGap), math.min(14.0, maxGap))
        .toDouble();

    // Réserve hauteur pour scrim + texte (évite coupe bas d’image).
    final blockHeight = signatureHeight + creatorGap + creatorFont * 1.55;
    final left = w - margin - signatureWidth;
    final top = (h - margin - blockHeight).clamp(0.0, h);

    return FunetSignatureOverlayGeometry(
      videoSize: videoSize,
      signatureRect: Rect.fromLTWH(left, top, signatureWidth, signatureHeight),
      creatorFontSize: creatorFont,
      creatorGap: creatorGap,
      margin: margin,
      aspectRatio: aspect,
    );
  }
}

class FunetSignatureOverlayGeometry {
  const FunetSignatureOverlayGeometry({
    required this.videoSize,
    required this.signatureRect,
    required this.creatorFontSize,
    required this.creatorGap,
    required this.margin,
    required this.aspectRatio,
  });

  final Size videoSize;
  final Rect signatureRect;
  final double creatorFontSize;
  final double creatorGap;
  final double margin;
  final double aspectRatio;

  Rect get creatorRect {
    return Rect.fromLTWH(
      signatureRect.left,
      signatureRect.bottom + creatorGap,
      signatureRect.width,
      creatorFontSize * 1.55,
    );
  }

  bool get isVertical => aspectRatio < 0.85;
  bool get isSquare => aspectRatio >= 0.85 && aspectRatio <= 1.2;
  bool get isHorizontal => aspectRatio > 1.2;
}
