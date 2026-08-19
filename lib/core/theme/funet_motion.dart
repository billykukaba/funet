import 'package:flutter/material.dart';

/// Charte de mouvement FUNET — une seule source de vérité.
///
/// Principes : sobriété, easeOutCubic à l’entrée, easeInCubic à la sortie,
/// jamais de bounce (`easeOutBack`). Respect de `disableAnimations`.
abstract final class FunetMotion {
  // —— Durées ——
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 280);
  static const Duration panel = Duration(milliseconds: 300);

  /// Ouverture de médias / routes immersives (hors onglets).
  static const Duration route = Duration(milliseconds: 240);

  /// Apparition / disparition de contenu (messages, chips, overlays).
  static const Duration appear = standard;
  static const Duration disappear = fast;

  /// Feedback presse (boutons, cartes).
  static const Duration press = fast;

  /// Pulse / shimmer de chargement (boucles).
  static const Duration pulse = Duration(milliseconds: 1100);

  // —— Courbes ——
  static const Curve standardCurve = Curves.easeOutCubic;

  /// Ancien easeOutBack retiré — trop rebondissant pour un rendu luxe.
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve decelerate = Curves.decelerate;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve emphasizedCurve = emphasized;
  static const Curve enterCurve = standardCurve;

  /// Échelle presse recommandée (cartes / boutons) — 100 → 98 → 100.
  static const double pressScale = 0.98;

  /// Alias cartes publication / pressables.
  static const double cardPressScale = pressScale;

  /// Micro-presse (icônes / chips / réactions).
  static const double microPressScale = 0.92;

  /// Survol desktop discret.
  static const double hoverScale = 1.04;

  static bool reduce(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  static Duration duration(BuildContext context, Duration preferred) {
    return reduce(context) ? Duration.zero : preferred;
  }

  static Curve curve(BuildContext context, [Curve preferred = standardCurve]) {
    return reduce(context) ? Curves.linear : preferred;
  }
}
