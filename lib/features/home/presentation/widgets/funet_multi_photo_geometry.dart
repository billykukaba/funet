import 'package:flutter/material.dart';

/// ============================================================
/// FUNET — GÉOMÉTRIE MULTI-PHOTO (2 · 3 IMAGES)
/// ============================================================
///
/// Téléphone = 8,00 m
///
/// FORMAT B — 2 photos (cadre large, respiration discrète) :
///   contenu   = 7,36 × 7,36  (ratio 1:1)
///   inset G/D = 0,32 / 0,32
///
/// FORMAT A — 3 photos (petite respiration vs plein bord) :
///   contenu   = 7,44 × 7,44
///   inset G/D = 0,28 / 0,28
///
/// Séparateur : interstice transparent (révèle FunetBackgroundLayer).
/// Coins arrondis extérieurs ; réactions alignées au cadre.
/// HAUTEUR / LARGEUR verrouillées — ne pas modifier sans validation.
/// ============================================================

enum FunetMultiPhotoKind {
  two,
  three,
}

class FunetMultiPhotoGeometry {
  static const double phoneWidth = 8.0;

  // ---------------------------------------------------------------------------
  // FORMAT A — 3 photos
  // ---------------------------------------------------------------------------

  static const double threeMediaWidth = 7.44;
  static const double threeMediaHeight = 7.44;
  static const double threeLeftInset = 0.28;
  static const double threeRightMargin = 0.28;

  // ---------------------------------------------------------------------------
  // FORMAT B — 2 photos
  // ---------------------------------------------------------------------------

  static const double twoMediaWidth = 7.36;
  static const double twoMediaHeight = 7.36;
  static const double twoLeftInset = 0.32;
  static const double twoRightMargin = 0.32;

  /// Alias historiques → FORMAT A (3 photos).
  static const double mediaWidth = threeMediaWidth;
  static const double mediaHeight = threeMediaHeight;
  static const double contentWidth = threeMediaWidth;
  static const double contentHeight = threeMediaHeight;
  static const double leftInset = threeLeftInset;
  static const double rightMargin = threeRightMargin;
  static const double halfWidth = threeMediaWidth / 2;
  static const double halfHeight = threeMediaHeight / 2;
  static const double ratio = threeMediaWidth / threeMediaHeight;

  /// Gutter interne (mètres).
  static const double separator = 0.05;

  /// Coins extérieurs visibles, premium.
  static const double cornerRadius = 0.30;
  static const double mediaToActionsGap = 0.22;

  static double scaleFor(double availableWidth) =>
      availableWidth / phoneWidth;

  static double mediaWidthFor(FunetMultiPhotoKind kind) => switch (kind) {
        FunetMultiPhotoKind.two => twoMediaWidth,
        FunetMultiPhotoKind.three => threeMediaWidth,
      };

  static double mediaHeightFor(FunetMultiPhotoKind kind) => switch (kind) {
        FunetMultiPhotoKind.two => twoMediaHeight,
        FunetMultiPhotoKind.three => threeMediaHeight,
      };

  static double leftInsetFor(FunetMultiPhotoKind kind) => switch (kind) {
        FunetMultiPhotoKind.two => twoLeftInset,
        FunetMultiPhotoKind.three => threeLeftInset,
      };

  static double rightMarginFor(FunetMultiPhotoKind kind) => switch (kind) {
        FunetMultiPhotoKind.two => twoRightMargin,
        FunetMultiPhotoKind.three => threeRightMargin,
      };

  static bool validateGeometry() {
    const threeTotal =
        threeLeftInset + threeMediaWidth + threeRightMargin;
    const twoTotal = twoLeftInset + twoMediaWidth + twoRightMargin;
    final threeOk = (threeTotal - phoneWidth).abs() < 1e-9 &&
        (threeMediaWidth - threeMediaHeight).abs() < 1e-9;
    final twoOk = (twoTotal - phoneWidth).abs() < 1e-9 &&
        (twoMediaWidth - twoMediaHeight).abs() < 1e-9;
    return threeOk && twoOk;
  }

  static double cellWidthFor(FunetMultiPhotoKind kind, double scale) =>
      (mediaWidthFor(kind) * scale - separator * scale) / 2;

  static double cellWidth(double scale) =>
      cellWidthFor(FunetMultiPhotoKind.three, scale);

  static double rightCellHeight(double scale) =>
      (threeMediaHeight * scale - separator * scale) / 2;
}
