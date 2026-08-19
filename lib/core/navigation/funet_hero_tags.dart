/// Tags Hero partagés (avatars / médias) — navigation douce FUNET.
abstract final class FunetHeroTags {
  static String avatar(String userId, {String? scope}) {
    if (scope == null || scope.isEmpty) return 'funet-avatar-$userId';
    return 'funet-avatar-$userId-$scope';
  }

  /// Tag unique pour une photo (index optionnel pour galeries Module 7).
  static String media(String publicationId, {int? index}) {
    if (index == null) return 'funet-media-$publicationId';
    return 'funet-media-$publicationId-$index';
  }

  static String profileCover(String userId) => 'funet-cover-$userId';
}
