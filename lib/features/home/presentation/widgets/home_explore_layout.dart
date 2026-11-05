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
    // 5 photos — grille 2|3, aucun badge.
    'p5': [
      'https://picsum.photos/seed/gallery-a/600/800',
      'https://picsum.photos/seed/gallery-b/600/800',
      'https://picsum.photos/seed/gallery-c/600/800',
      'https://picsum.photos/seed/gallery-d/600/800',
      'https://picsum.photos/seed/gallery-e/600/800',
    ],
    // 6 photos — 5 visibles +1.
    'p5b': [
      'https://picsum.photos/seed/fusion6-a/600/800',
      'https://picsum.photos/seed/fusion6-b/600/800',
      'https://picsum.photos/seed/fusion6-c/600/800',
      'https://picsum.photos/seed/fusion6-d/600/800',
      'https://picsum.photos/seed/fusion6-e/600/800',
      'https://picsum.photos/seed/fusion6-f/600/800',
    ],
    // 8 photos — 5 visibles +3.
    'p5c': [
      'https://picsum.photos/seed/fusion8-a/600/800',
      'https://picsum.photos/seed/fusion8-b/600/800',
      'https://picsum.photos/seed/fusion8-c/600/800',
      'https://picsum.photos/seed/fusion8-d/600/800',
      'https://picsum.photos/seed/fusion8-e/600/800',
      'https://picsum.photos/seed/fusion8-f/600/800',
      'https://picsum.photos/seed/fusion8-g/600/800',
      'https://picsum.photos/seed/fusion8-h/600/800',
    ],
    // FORMAT A — 3 photos (gauche pleine hauteur + 2 empilées à droite).
    'p8': [
      'https://picsum.photos/seed/split-a/800/1000',
      'https://picsum.photos/seed/split-b/600/500',
      'https://picsum.photos/seed/split-c/600/500',
    ],
    // FORMAT B — 2 photos côte à côte.
    'p8b': [
      'https://picsum.photos/seed/two-a/800/1000',
      'https://picsum.photos/seed/two-b/800/1000',
    ],
    'p7': [
      'https://picsum.photos/seed/four-a/600/800',
      'https://picsum.photos/seed/four-b/600/800',
      'https://picsum.photos/seed/four-c/600/800',
      'https://picsum.photos/seed/four-d/600/800',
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

  /// Padding horizontal du fil Home autour de chaque carte.
  static double feedHorizontalPadding(double screenWidth) =>
      screenWidth >= 800 ? 16.0 : 8.0;

  static double maxFeedWidth(double screenWidth) {
    if (screenWidth >= FunetBreakpoints.wide) {
      return FunetBreakpoints.feedMaxWidth + 80;
    }
    if (screenWidth >= FunetBreakpoints.desktop) {
      return FunetBreakpoints.feedMaxWidth + 20;
    }
    return screenWidth;
  }

  /// Largeur relative d'une publication photo centrée (sur 10 unités).
  static const double photoWidthFactor = 0.45;
}
