/// Bus léger Home — double-tap média → pulse Like/Favorite (Module 6).
abstract final class HomePublicationPulseBus {
  static final Map<String, void Function()> _like = {};
  static final Map<String, void Function()> _favorite = {};

  static void registerLike(String publicationId, void Function() trigger) {
    _like[publicationId] = trigger;
  }

  static void unregisterLike(String publicationId, void Function() trigger) {
    if (_like[publicationId] == trigger) _like.remove(publicationId);
  }

  static void pulseLike(String publicationId) => _like[publicationId]?.call();

  static void registerFavorite(String publicationId, void Function() trigger) {
    _favorite[publicationId] = trigger;
  }

  static void unregisterFavorite(
    String publicationId,
    void Function() trigger,
  ) {
    if (_favorite[publicationId] == trigger) _favorite.remove(publicationId);
  }

  static void pulseFavorite(String publicationId) =>
      _favorite[publicationId]?.call();
}
