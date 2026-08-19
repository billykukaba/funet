/// Proportions / chrome des boutons de réactions Home · Flow.
///
/// Une seule source pour éviter des cercles arbitraires page par page.
abstract final class FunetReactionChrome {
  /// Contour circulaire (px).
  static const double strokeWidth = 1.0;

  /// Ratio diamètre icône glyph / diamètre cercle (hors Like dédié).
  static const double iconRatio = 0.48;

  /// Zone Like interne / diamètre cercle.
  static const double likeInnerRatio = 0.86;

  /// Favorite interne / diamètre cercle.
  static const double favoriteInnerRatio = 0.86;

  // —— Home (pied de publication) ——
  static const double homeButtonSize = 42;
  static const double homeSpacing = 14;

  // —— Home vidéo active (barre bas) ——
  static const double videoButtonSize = 38;
  static const double videoSpacing = 12;

  // —— Flow rail vertical ——
  static const double flowButtonSize = 46;
  static const double flowSpacing = 14;
  static const double flowRailGap = 12;

  // —— Flow short clips (compat aliases) ——
  static const double shortButtonSize = flowButtonSize;
  static const double shortSpacing = flowSpacing;
}
