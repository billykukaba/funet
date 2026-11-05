/// ============================================================
/// FUNET — HOME — SHORT LIVE
/// ============================================================
///
/// Géométrie validée (référence YouTube Shorts shelf, audit) :
///
///   0,55 + 3,35 + 0,20 + 3,35 + 0,55 = 8,00 m
///
/// → exactement 2 cartes entièrement visibles.
///
/// Short Live = extrait court issu d'une Live (pas la Live complète).
/// ============================================================
abstract final class FunetHomeShortLiveGeometry {
  static const double referencePhoneWidth = 8.0;

  /// Marge gauche / droite de la rangée (symétrique).
  static const double sideInset = 0.55;

  static const double itemWidth = 3.35;
  static const double itemHeight = 5.00;
  static const double itemSpacing = 0.20;

  static const int maxItems = 6;

  /// Coins arrondis — visibles, premium.
  static const double cornerRadius = 0.28;

  static const double titleHeight = 0.45;

  /// ratioCarte = itemWidth / itemHeight ≈ 0,67
  static const double ratio = itemWidth / itemHeight;

  /// Extrait preview Home (secondes) — pas la Live complète.
  static const Duration previewDuration = Duration(seconds: 4);

  /// Durée lecture complète du Short Live en plein écran.
  static const Duration fullPlaybackDuration = Duration(seconds: 28);

  static double scaleFor(double phoneWidthMetersOrPx) =>
      phoneWidthMetersOrPx / referencePhoneWidth;

  /// Largeur occupée par 2 cartes + gutter + marges (= téléphone).
  static const double twoCardSpan =
      sideInset + itemWidth + itemSpacing + itemWidth + sideInset;

  static bool validateGeometry() {
    return (twoCardSpan - referencePhoneWidth).abs() < 1e-9 &&
        (sideInset - 0.55).abs() < 1e-9 &&
        (itemWidth - 3.35).abs() < 1e-9 &&
        (itemHeight - 5.00).abs() < 1e-9 &&
        (itemSpacing - 0.20).abs() < 1e-9 &&
        maxItems == 6;
  }
}
