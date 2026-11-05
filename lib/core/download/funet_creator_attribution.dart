import 'package:funet/core/interactions/funet_content_target.dart';

/// Résolution du nom du créateur original pour la signature téléchargée.
abstract final class FunetCreatorAttribution {
  FunetCreatorAttribution._();

  /// Longueur max affichée sous le logo (Unicode-aware via runes).
  static const int maxDisplayRunes = 28;

  /// Nom brut depuis la cible — jamais le téléchargeur.
  static String? rawCreatorName(FunetContentTarget target) {
    final fromField = target.creatorName?.trim();
    if (fromField != null && fromField.isNotEmpty) return fromField;
    // Compat : anciennes cibles stockaient l’auteur dans [subtitle].
    final sub = target.subtitle?.trim();
    if (sub != null && sub.isNotEmpty) return sub;
    return null;
  }

  /// Nom prêt pour le rendu, ou `null` si absent (pas d’invention).
  static String? displayCreatorName(FunetContentTarget target) {
    final raw = rawCreatorName(target);
    if (raw == null) return null;
    return ellipsize(raw, maxDisplayRunes);
  }

  static String ellipsize(String input, int maxRunes) {
    final runes = input.runes.toList();
    if (runes.length <= maxRunes) return input;
    if (maxRunes <= 1) return String.fromCharCodes(runes.take(1));
    return '${String.fromCharCodes(runes.take(maxRunes - 1))}…';
  }
}
