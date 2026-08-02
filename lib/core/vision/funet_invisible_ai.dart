/// Principes JARVIS « IA invisible » — intervention à valeur réelle uniquement.
abstract final class FunetInvisibleAiPolicy {
  /// JARVIS ne s’affiche pas sans valeur claire pour l’utilisateur.
  static const bool avoidNoise = true;

  /// Les suggestions doivent être actionnables (digest, aide, sécurité).
  static const bool requireActionableValue = true;

  /// Pas de bannières permanentes ni d’overlays bloquants par défaut.
  static const bool allowBlockingOverlay = false;

  /// Surfaces autorisées pour une intervention proactive.
  static const allowedSurfaces = <String>{
    'home_digest',
    'auth_assistant',
    'safety_nudge',
    'creator_insight',
  };

  static bool mayIntervene(String surface, {required bool hasUserValue}) {
    if (!hasUserValue) return false;
    if (!allowedSurfaces.contains(surface)) return false;
    return avoidNoise;
  }
}
