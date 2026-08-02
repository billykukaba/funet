import 'package:flutter/material.dart';

/// Ombres premium FUNET — profondeur soft multi-niveaux, jamais agressive.
abstract final class FunetShadows {
  static List<BoxShadow> get none => const [];

  /// Contact léger (chips, nav, hover).
  static List<BoxShadow> get low => [
        BoxShadow(
          color: Colors.black.withOpacity(0.14),
          blurRadius: 10,
          spreadRadius: -1,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get subtle => low;

  /// Modales / drawers.
  static List<BoxShadow> get medium => [
        BoxShadow(
          color: Colors.black.withOpacity(0.18),
          blurRadius: 18,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get soft => low;

  static List<BoxShadow> get card => [
        BoxShadow(
          color: Colors.black.withOpacity(0.16),
          blurRadius: 14,
          spreadRadius: -2,
          offset: const Offset(0, 5),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  /// Sheets / menus flottants.
  static List<BoxShadow> get floating => [
        BoxShadow(
          color: Colors.black.withOpacity(0.22),
          blurRadius: 24,
          spreadRadius: -4,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, -1),
        ),
      ];

  static List<BoxShadow> get elevated => floating;

  static List<BoxShadow> get whiteButton => [
        BoxShadow(
          color: Colors.black.withOpacity(0.14),
          blurRadius: 10,
          spreadRadius: -1,
          offset: const Offset(0, 3),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.06),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  /// Déprécié pour la navigation — préférer [FunetSelectedIconRing].
  static List<BoxShadow> get navGlow => const [];
}
