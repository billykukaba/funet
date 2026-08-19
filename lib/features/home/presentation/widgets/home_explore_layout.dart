import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';

enum HomeExploreLayoutKind {
  longVideo,
  discovert,
  fuWrite,
  photo,
  photoFusion,
}

/// Détection visuelle Home → Explore sans modifier le modèle Publication.
abstract final class HomeExploreLayout {
  static const galleryUrlsByPostId = <String, List<String>>{
    'p5': [
      'https://picsum.photos/seed/gallery-a/600/800',
      'https://picsum.photos/seed/gallery-b/600/800',
      'https://picsum.photos/seed/gallery-c/600/800',
      'https://picsum.photos/seed/gallery-d/600/800',
      'https://picsum.photos/seed/gallery-e/600/800',
    ],
  };

  static HomeExploreLayoutKind kindFor(Publication post) {
    if (post.isFuText) return HomeExploreLayoutKind.fuWrite;
    if (post.isDiscovert) return HomeExploreLayoutKind.discovert;
    if (post.isLongVideo) return HomeExploreLayoutKind.longVideo;
    if (galleryUrlsByPostId.containsKey(post.id)) {
      return HomeExploreLayoutKind.photoFusion;
    }
    return HomeExploreLayoutKind.photo;
  }

  static List<String> galleryUrlsFor(Publication post) {
    return galleryUrlsByPostId[post.id] ??
        [post.mediaUrl, post.mediaUrl, post.mediaUrl];
  }

  static double maxFeedWidth(double screenWidth) {
    if (screenWidth >= FunetBreakpoints.wide) {
      return FunetBreakpoints.feedMaxWidth + 80;
    }
    if (screenWidth >= FunetBreakpoints.desktop) {
      return FunetBreakpoints.feedMaxWidth + 20;
    }
    return screenWidth;
  }

  /// Largeur relative d'une publication photo (légèrement réduite, responsive).
  static double photoWidthFactorFor(double screenWidth) {
    if (screenWidth >= FunetBreakpoints.wide) return 0.46;
    if (screenWidth >= FunetBreakpoints.desktop) return 0.48;
    if (screenWidth >= FunetBreakpoints.tablet) return 0.52;
    return 0.58;
  }

  /// @Deprecated — préférer [photoWidthFactorFor].
  static const double photoWidthFactor = 0.58;

  /// Ratio photo unique (largeur / hauteur) — hauteur légèrement réduite vs 3/4.
  static const double photoAspectRatio = 0.78;

  /// Ratio galerie fusion — proche de la photo simple pour cohérence de grille.
  static const double photoFusionAspectRatio = 0.78;

  /// Largeur relative Futexte (réduction très subtile).
  /// Si [aesthetic] est fourni, ajuste légèrement la largeur de présentation.
  static double fuWriteWidthFactorFor(
    double screenWidth, {
    FuTextAesthetic? aesthetic,
  }) {
    late final double base;
    if (screenWidth >= FunetBreakpoints.desktop) {
      base = 0.94;
    } else if (screenWidth >= FunetBreakpoints.tablet) {
      base = 0.95;
    } else {
      base = 0.97;
    }
    return switch (aesthetic) {
      FuTextAesthetic.cyberMinimal => (base * 0.92).clamp(0.85, 1.0),
      FuTextAesthetic.elegantWave => (base * 0.96).clamp(0.88, 1.0),
      FuTextAesthetic.neonGlow => (base * 0.98).clamp(0.90, 1.0),
      FuTextAesthetic.softGradient => (base * 0.97).clamp(0.88, 1.0),
      null => base,
    };
  }

  /// Petit écart entre les 2 réactions Futexte et le bord droit du bloc.
  static const double fuWriteReactionEdgeGap = 8;

  /// Biais horizontal photo/fusion : 0 = centré, −1 = collé à gauche.
  /// Valeur négative légère → légèrement plus à gauche sans déborder.
  static const double photoHorizontalBias = -0.22;

  /// Inset gauche calculé pour aligner le contenu dans la grille Home.
  static double contentLeftInset({
    required double maxWidth,
    required double contentWidth,
    double bias = photoHorizontalBias,
  }) {
    final leftover = (maxWidth - contentWidth).clamp(0.0, double.infinity);
    final t = ((bias + 1) / 2).clamp(0.0, 1.0);
    return leftover * t;
  }
}
