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

  /// Accusé bref d’un like — même durée que le feedback presse.
  static const Duration like = fast;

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

  /// Entrée courte, sans rebond — même courbe que [standardCurve].
  static const Curve softSnap = standardCurve;

  /// Courbe des micro-réactions — même famille que l’entrée.
  static const Curve reactionCurve = standardCurve;

  /// Échelle presse recommandée (cartes / boutons) — 100 → 98 → 100.
  static const double pressScale = 0.98;

  /// Micro-décalage du partage, du même ordre que le commentaire (−1,6 px).
  static const double shareLiftX = 1.2;
  static const double shareLiftY = -1.8;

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
