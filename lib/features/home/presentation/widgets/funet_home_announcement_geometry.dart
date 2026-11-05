/// ============================================================
/// FUNET — HOME — ANNONCES
/// ============================================================
///
/// Une annonce = publication qui annonce quelque chose
/// à venir dans le futur.
///
/// largeur  = 3 m
/// hauteur  = 3,5 m
/// séparation = 0,1 m
///
/// Le 3ᵉ élément est partiellement visible (scroll hint).
/// ============================================================
abstract final class FunetHomeAnnouncementGeometry {
  static const double referencePhoneWidth = 8.0;

  static const double itemWidth = 3.0;
  static const double itemHeight = 3.5;
  static const double itemSpacing = 0.1;

  static const double cornerRadius = 0.22;

  static double scaleFor(double phoneWidthMetersOrPx) =>
      phoneWidthMetersOrPx / referencePhoneWidth;

  /// Largeur occupée par 2 cartes + 1 séparateur (mètres).
  static const double twoItemsSpan = itemWidth + itemSpacing + itemWidth;

  /// Avec viewport = 8 m : reste pour le début de la 3ᵉ carte.
  static const double thirdPeekMeters =
      referencePhoneWidth - twoItemsSpan - itemSpacing;

  static bool validateGeometry() {
    return itemWidth == 3.0 &&
        itemHeight == 3.5 &&
        itemSpacing == 0.1 &&
        thirdPeekMeters > 0;
  }
}
