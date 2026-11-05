import 'package:flutter/material.dart';

/// Espacements uniformes FUNET.
///
/// API historique (xs/s/m/l…) conservée pour ne pas décaler les layouts.
/// Tokens officiels du thème unique ajoutés en alias (xxs/sm/md/lg…).
abstract final class FunetSpacing {
  FunetSpacing._();

  // —— API historique (layouts existants) ——
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl20 = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  // —— Tokens officiels thème unique (alias) ——
  static const double xxs = xs;
  static const double sm = m;
  static const double md = l;
  static const double lg = xl20;

  /// Alias sémantiques.
  static const double space4 = xs;
  static const double space8 = s;
  static const double space12 = m;
  static const double space16 = l;
  static const double space20 = xl20;
  static const double space24 = xl;
  static const double space32 = xxl;
  static const double space40 = xxxl;
  static const double space48 = huge;

  static const EdgeInsets pagePadding = EdgeInsets.all(l);
  static const EdgeInsets pagePaddingH = EdgeInsets.symmetric(horizontal: l);
  static const EdgeInsets cardPadding = EdgeInsets.all(m);
  static const EdgeInsets sectionGap = EdgeInsets.only(bottom: xl);
}
