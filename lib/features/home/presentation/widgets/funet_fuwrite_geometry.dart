/// ============================================================
/// FUNET — GÉOMÉTRIE FUWRITE (3 FORMATS)
/// ============================================================
///
/// Référence X mobile (audit validé) — proportions, pas pixels Flutter.
///
/// Téléphone = 8 m
///
///   marge gauche → avatar = 0,34 m
///   avatar                  = 0,88 m
///   gutter                  = 0,16 m  (0,17 audit → arrondi total 8)
///   contenu                 = 6,26 m
///   marge droite            = 0,36 m
///   TOTAL                   = 8,00 m
///
/// FORMAT 1 PHOTO : ratio 336/224 = 1,5
///   hauteur = 6,26 / (336/224) ≈ 4,173 m
///
/// FORMAT 2 VIDÉO : ratio 335/190 ≈ 1,763
///   hauteur = 6,26 / (335/190) ≈ 3,551 m
///
/// FORMAT 3 TEXTE : pas de média
///
/// Actions horizontales sous le contenu (pas de rail vertical photo).
/// ============================================================

enum FunetFuWriteMediaKind {
  none,
  photo,
  video,
}

class FunetFuWriteGeometry {
  static const double phoneWidth = 8.0;

  static const double leftMargin = 0.34;
  static const double avatarSize = 0.88;

  /// Gutter avatar → contenu (0,17 m audit, arrondi pour total exact 8 m).
  static const double gutter = 0.16;
  static const double contentWidth = 6.26;
  static const double rightMargin = 0.36;

  /// Gaps verticaux (échelle largeur → mètres conceptuels).
  static const double textToMediaGap = 0.36;
  static const double mediaToActionsGap = 0.28;
  static const double textToActionsGap = 0.28;

  static const double mediaCornerRadius = 0.30;

  /// FORMAT 1 — FuWrite + PHOTO (réf. 336×224).
  static const double photoAspectRatio = 336 / 224;
  static const double photoHeight = contentWidth / photoAspectRatio;

  /// FORMAT 2 — FuWrite + VIDÉO (réf. 335×190).
  static const double videoAspectRatio = 335 / 190;
  static const double videoHeight = contentWidth / videoAspectRatio;

  static double scaleFor(double availableWidth) =>
      availableWidth / phoneWidth;

  static double mediaHeightFor(FunetFuWriteMediaKind kind) {
    switch (kind) {
      case FunetFuWriteMediaKind.photo:
        return photoHeight;
      case FunetFuWriteMediaKind.video:
        return videoHeight;
      case FunetFuWriteMediaKind.none:
        return 0;
    }
  }

  static double aspectRatioFor(FunetFuWriteMediaKind kind) {
    switch (kind) {
      case FunetFuWriteMediaKind.photo:
        return photoAspectRatio;
      case FunetFuWriteMediaKind.video:
        return videoAspectRatio;
      case FunetFuWriteMediaKind.none:
        return 0;
    }
  }

  static bool validateGeometry() {
    const total =
        leftMargin + avatarSize + gutter + contentWidth + rightMargin;
    return (total - phoneWidth).abs() < 0.000001;
  }
}
