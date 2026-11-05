import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Rôles sémantiques FUNET — le bleu de marque est **réservé**, pas omniprésent.
///
/// Utiliser ces tokens plutôt que [FunetColors.funetBlue] / `.cyan` directement,
/// sauf cas listés dans [brandAllowed].
abstract final class FunetColorRoles {
  // —— Surfaces (~70 % de l’UI) ——
  static const Color backgroundPrimary = FunetColors.background;
  static const Color backgroundSecondary = FunetColors.ink;
  static const Color surfacePrimary = FunetColors.surface;
  static const Color surfaceSecondary = FunetColors.surfaceSecondary;
  static const Color surfaceElevated = FunetColors.surfaceElevated;

  /// Alias historiques.
  static const Color background = backgroundPrimary;
  static const Color surface = surfacePrimary;
  static const Color onSurface = FunetColors.textPrimary;

  static const Color neutralSurface = Color(0x0FFFFFFF); // white ~6%
  static const Color neutralSurfaceStrong = Color(0x1AFFFFFF); // white ~10%
  static const Color neutralBorder = Color(0x24FFFFFF); // white ~14%
  static const Color neutralBorderSubtle = Color(0x14FFFFFF); // white ~8%
  static const Color divider = Color(0x14FFFFFF);
  static const Color borderSubtle = neutralBorderSubtle;
  static const Color borderStrong = Color(0x38FFFFFF); // white ~22%

  // —— Texte & icônes ——
  static const Color textPrimary = FunetColors.textPrimary;
  static const Color textSecondary = FunetColors.textSecondary;
  static const Color textMuted = FunetColors.textMuted;
  static const Color secondaryText = FunetColors.textSecondary;
  static const Color tertiaryText = FunetColors.textMuted;
  static const Color iconPrimary = FunetColors.textPrimary;
  static const Color iconSecondary = Color(0xB8FFFFFF); // white ~72%
  static const Color neutralIcon = iconSecondary;
  static const Color inactiveIndicator = Color(0x8CFFFFFF); // white ~55%

  // —— Actions ——
  /// CTA principal unique (Publier, Continuer, Confirmer…).
  static const Color primaryAction = FunetColors.primary;
  static const Color onPrimaryAction = FunetColors.white;

  /// Secondaire : blanc / noir — **pas** de bleu.
  static const Color secondaryAction = FunetColors.white;
  static const Color onSecondaryAction = FunetColors.black;
  static const Color secondaryOutline = Color(0xD9FFFFFF); // white ~85%

  /// Tertiaire : transparent, texte neutre.
  static const Color tertiaryAction = FunetColors.transparent;
  static const Color onTertiaryAction = Color(0xD9FFFFFF);

  static const Color destructiveAction = FunetColors.error;
  static const Color onDestructiveAction = FunetColors.white;

  // —— Indicateurs (bleu autorisé) ——
  static const Color activeIndicator = FunetColors.primary;
  static const Color brandAccent = Color(0xE619A9FF); // primary ~90%
  static const Color brandAccentSoft = FunetColors.primarySoft;
  /// Rempli discret pour l’icône de navigation active (~8 %).
  static const Color activeNavFill = Color(0x1419A9FF);

  /// Bordure fine du cercle de navigation active.
  static const Color activeNavBorder = Color(0xCC19A9FF); // ~80%
  static const Color activeIconColor = FunetColors.white;
  static const Color inactiveIconColor = inactiveIndicator;
  static const Color focusRing = Color(0x8C19A9FF); // primary ~55%
  static const Color unreadDot = FunetColors.primary;
  static const Color verifiedState = FunetColors.primary;
  static const Color newBadge = Color(0xE619A9FF);

  // —— États non-bleus ——
  static const Color successState = FunetColors.successGreen;
  static const Color liveState = FunetColors.liveRed;
  static const Color onlineState = FunetColors.successGreen;
  static const Color warningState = FunetColors.warningAmber;
  static const Color favoriteState = FunetColors.favoriteGold;
  static const Color premiumState = FunetColors.favoriteGold;
  static const Color eventState = FunetColors.eventPurple;
  static const Color likeActive = FunetColors.likeRed;

  // —— Omni (bleu plus visible, intentionnel) ——
  static const Color omniListening = FunetColors.primary;
  static const Color omniProcessing = Color(0xFF5B8CFF);
  static const Color omniIdle = Color(0x59FFFFFF); // white ~35%
  static const Color omniResponse = Color(0xBF19A9FF); // primary ~75%
  static const Color omniError = FunetColors.error;

  // —— Fusion ——
  static const Color fusionActiveSpeaker = FunetColors.primary;
  static const Color fusionIdleBorder = Color(0x24FFFFFF);
  static const Color fusionMicMuted = Color(0x73FFFFFF); // white ~45%

  // —— Réactions publications ——
  static const Color reactionIcon = FunetColors.white;
  static const Color reactionCircleFill = Color(0x8C000000); // black ~55%
  static const Color reactionCircleBorder = Color(0x24FFFFFF);
  static const Color reactionCount = Color(0xD9FFFFFF);

  // —— Thème clair (surfaces) ——
  static const Color lightBackground = FunetColors.white;
  static const Color lightSurface = Color(0xFFF5F5F5);
  static const Color lightSurfaceElevated = Color(0xFFEEEEEE);
  static const Color lightTextPrimary = FunetColors.black;
  static const Color lightTextSecondary = Color(0xFF5A5A5A);
  static const Color lightBorder = Color(0x1A000000);

  /// Cas où le bleu de marque est volontairement autorisé.
  static const brandAllowed = <String>{
    'activeTab',
    'importantLink',
    'selectedState',
    'omniListening',
    'omniProcessing',
    'fusionActiveSpeaker',
    'primaryConfirm',
    'progressIndicator',
    'officialBadge',
    'verifiedBadge',
    'activeTranslation',
    'keyboardFocus',
    'unreadIndicator',
    'subtleBrandAccent',
  };
}
