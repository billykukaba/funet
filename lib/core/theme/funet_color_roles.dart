import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Rôles sémantiques FUNET — le bleu de marque est **réservé**, pas omniprésent.
///
/// Utiliser ces tokens plutôt que [FunetColors.logoBlue] / `.cyan` directement,
/// sauf pour les cas listés dans [FunetColorRoles.brandAllowed].
abstract final class FunetColorRoles {
  // —— Surfaces neutres (majorité de l’UI) ——
  static const Color background = FunetColors.background;
  static const Color surface = FunetColors.surface;
  static const Color onSurface = FunetColors.white;
  static Color get neutralSurface => Colors.white.withOpacity(0.06);
  static Color get neutralSurfaceStrong => Colors.white.withOpacity(0.1);
  static Color get neutralBorder => Colors.white.withOpacity(0.12);
  static Color get neutralBorderSubtle => Colors.white.withOpacity(0.08);
  static Color get neutralIcon => Colors.white.withOpacity(0.72);
  static Color get secondaryText => Colors.white.withOpacity(0.55);
  static Color get tertiaryText => Colors.white.withOpacity(0.42);

  // —— Actions ——
  /// Confirmation / CTA principal uniquement.
  static const Color primaryAction = FunetColors.logoBlue;
  static const Color onPrimaryAction = FunetColors.white;

  /// Secondaire : blanc, noir, gris, outline neutre — **pas** de bleu.
  static const Color secondaryAction = FunetColors.white;
  static const Color onSecondaryAction = FunetColors.black;
  static Color get secondaryOutline => Colors.white.withOpacity(0.85);

  static const Color destructiveAction = Color(0xFFE53935);
  static const Color onDestructiveAction = FunetColors.white;

  // —— États & indicateurs (bleu autorisé) ——
  /// Onglet actif, focus clavier, sélection discrète.
  static const Color activeIndicator = FunetColors.logoBlue;

  /// Progression, badge officiel, écoute Jarvis (discret).
  static Color get brandAccent => FunetColors.logoBlue.withOpacity(0.9);
  static Color get brandAccentSoft => FunetColors.logoBlue.withOpacity(0.18);
  static Color get focusRing => FunetColors.logoBlue.withOpacity(0.45);

  // —— États non-bleus ——
  static const Color successState = Color(0xFF2EBD59);
  static const Color liveState = Color(0xFFE53935);
  static const Color onlineState = Color(0xFF2EBD59);
  static const Color premiumState = Color(0xFFFFD54F);
  static const Color warningState = Color(0xFFFFB300);

  // —— Réactions publications ——
  static const Color reactionIcon = FunetColors.white;
  static Color get reactionCircleFill => Colors.black.withOpacity(0.55);
  static Color get reactionCircleBorder => Colors.white.withOpacity(0.14);

  /// Cas où le bleu de marque est volontairement autorisé.
  static const brandAllowed = <String>{
    'activeTab',
    'importantLink',
    'selectedState',
    'jarvisListening',
    'fusionActiveSpeaker',
    'primaryConfirm',
    'progressIndicator',
    'officialBadge',
    'activeTranslation',
    'keyboardFocus',
    'subtleBrandAccent',
  };
}
