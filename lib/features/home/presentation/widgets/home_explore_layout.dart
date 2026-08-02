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

  /// Largeur relative d'une publication photo centrée (sur 10 unités).
  static const double photoWidthFactor = 0.45;
}
