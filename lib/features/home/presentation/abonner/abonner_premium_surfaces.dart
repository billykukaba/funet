import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Tokens visuels — fonctionnalité S’abonner uniquement.
///
/// Fondation Prompt 1 : BLACK · DEPTH · PRECISION · SPACE · FUNET BLUE.
/// Ne remplace pas le thème global ; ne change pas la logique métier.
abstract final class AbonnerPremiumSurfaces {
  /// Canvas OLED profond.
  static Color get canvas => HomeFunetSignature.blackBackground;

  /// Surface chrome (header / recherche) — strate subtile.
  static Color get chrome => HomeFunetSignature.blackSurface;

  /// Fill capsule / pastille — quasi invisible.
  static Color get chromeFill => FunetAppearance.instance.isDark
      ? const Color(0x140A0A0C)
      : const Color(0x14000000);

  /// Micro-bordure.
  static Color get hairline => FunetAppearance.instance.isDark
      ? const Color(0x14FFFFFF)
      : const Color(0x14000000);

  /// Micro-bordure teintée FUNET Blue (focus / actif).
  static const Color hairlineAccent = Color(0x2800A3FF);

  /// Largeur contenu desktop élégante (fallback).
  static const double maxContentWidth = 720;

  /// Marge horizontale page (fallback — préférer [pagePadFor]).
  static const double pagePadH = FunetSpacing.l;

  static double maxContentWidthFor(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 600) return double.infinity;
    if (w < 900) return 680;
    return 720;
  }

  static double pagePadFor(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 360) return 12;
    if (w >= 900) return 20;
    return pagePadH;
  }

  static const double headerTop = 8;
  static const double headerBottom = 6;
  static const double headerToTabs = 8;
  static const double tabsToSearch = 12;
  static const double searchToList = 12;
  static const double sectionTitleTop = 16;
  static const double sectionTitleBottom = 10;
  static const double rowGap = 8;
  static const double backToTitleGap = 10;
  static const double sectionAppearOffsetY = 5;

  static const double titleSize = 23;
  static const double subtitleSize = 12.5;
  static const double tabLabelSize = 13.5;
  static const double sectionTitleSize = 13.5;
  static const double sectionTitleEditorialSize = 14;
  static const double badgeSize = 10.5;
  static const double searchHeight = 46;
  static const double searchRadius = 14;
  static const double backCapsuleSize = 42;

  /// Profile discovery row.
  static const double profileAvatarSize = 52;
  static const double profileRowRadius = 14;
  static const double profileRowPadV = 10;
  static const double profileRowPadH = 10;
  static const double profileNameSize = 15.5;
  static const double profileMetaSize = 12;
  static const double profileAvatarGap = 12;

  static Color get titleColor => FunetColorRoles.textPrimary.withOpacity(0.96);

  static Color get subtitleColor => FunetColorRoles.textMuted;

  /// Label tab actif — hiérarchie (bleu = indicateur uniquement).
  static Color get tabActiveLabel => FunetColorRoles.textPrimary.withOpacity(0.96);

  static Color get tabActive => FunetColorRoles.activeIndicator;

  static Color get tabInactive => FunetColorRoles.textSecondary.withOpacity(0.72);

  static Color get sectionTitle => FunetColorRoles.textPrimary.withOpacity(0.82);

  static Color get sectionTitleEditorial =>
      FunetColorRoles.textPrimary.withOpacity(0.90);

  static Color get metaMuted => FunetColorRoles.textMuted;

  static Color get searchFill => FunetAppearance.instance.isDark
      ? const Color(0xFF0A0A0C)
      : const Color(0xFFF3F1EB);

  static Color get searchFillFocused => FunetAppearance.instance.isDark
      ? const Color(0xFF0E0E12)
      : const Color(0xFFFFFFFF);

  static Color get searchHint => FunetColorRoles.textMuted.withOpacity(0.86);

  /// Surface légère sous une ligne profil (pas une grosse carte).
  static Color get profileRowFill => FunetAppearance.instance.isDark
      ? const Color(0x0AFFFFFF)
      : const Color(0x0F000000);

  static Color get profileRowFillHover => FunetAppearance.instance.isDark
      ? const Color(0x12FFFFFF)
      : const Color(0x14000000);

  /// Indicateur d’onglet — fin, précis.
  static const double tabIndicatorWeight = 2;

  static const double tabBarHeight = 42;

  static BoxDecoration profileRowDecoration({bool elevated = false}) {
    return BoxDecoration(
      color: elevated ? profileRowFillHover : profileRowFill,
      borderRadius: BorderRadius.circular(profileRowRadius),
      border: Border.all(
        color: elevated
            ? hairlineAccent.withOpacity(0.55)
            : hairline,
        width: 0.55,
      ),
      boxShadow: elevated
          ? HomeFunetSignature.depthChrome(strength: 0.55)
          : HomeFunetSignature.depthChrome(strength: 0.35),
    );
  }

  static BoxDecoration profileAvatarDecoration() {
    return BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: hairline, width: 0.55),
      boxShadow: HomeFunetSignature.depthChrome(strength: 0.5),
    );
  }

  /// Pastille compteur invitations — petit indicateur premium.
  static BoxDecoration inviteBadgeDecoration() {
    return BoxDecoration(
      color: FunetColorRoles.activeNavFill,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(
        color: FunetColorRoles.activeIndicator.withOpacity(0.35),
        width: 0.6,
      ),
    );
  }

  static List<BoxShadow> chromeDepth({double strength = 1}) {
    return HomeFunetSignature.depthChrome(strength: strength * 0.75);
  }

  // —— Magnetic Subscribe ——

  static const double magneticHeight = 34;
  static const double magneticRadius = 11;
  static const double magneticPadH = 12;

  static Color get magneticFill => FunetAppearance.instance.isDark
      ? const Color(0xFF121216)
      : const Color(0xFF171717);

  static Color get magneticFillHover => FunetAppearance.instance.isDark
      ? const Color(0xFF18181E)
      : const Color(0xFF222222);

  static Color get magneticFillFollowing => FunetAppearance.instance.isDark
      ? const Color(0xFF0A0A0C)
      : const Color(0xFFF7F6F2);

  static Color get magneticBorder => hairline;

  static Color get magneticBorderHover => hairlineAccent;

  static Color get magneticLabel => FunetAppearance.instance.isDark
      ? Colors.white.withOpacity(0.94)
      : const Color(0xFFF7F6F2);

  static Color get magneticLabelFollowing => FunetColorRoles.textPrimary.withOpacity(0.78);

  // —— Invitations ——

  static const double inviteCardRadius = 14;
  static const double inviteCardPad = 12;
  static const double inviteAvatarSize = 48;
  static const double inviteGap = 10;
  static const double inviteActionHeight = 34;

  /// Aligné sur [profileRowFill] — même famille de surfaces.
  static Color get inviteCardFill => profileRowFill;

  static Color get inviteCardFillHover => profileRowFillHover;

  static Color get inviteMessageFill => FunetAppearance.instance.isDark
      ? const Color(0x08FFFFFF)
      : const Color(0x0A000000);

  static Color get inviteTypeLabel =>
      FunetColorRoles.activeIndicator.withOpacity(0.58);

  static Color get inviteAcceptFill => FunetAppearance.instance.isDark
      ? const Color(0xFF0A2438)
      : const Color(0xFFE8F6FF);

  static Color get inviteAcceptBorder =>
      FunetColorRoles.activeIndicator.withOpacity(0.38);

  static BoxDecoration inviteCardDecoration({bool elevated = false}) {
    return BoxDecoration(
      color: elevated ? inviteCardFillHover : inviteCardFill,
      borderRadius: BorderRadius.circular(inviteCardRadius),
      border: Border.all(
        color: elevated ? hairlineAccent.withOpacity(0.5) : hairline,
        width: 0.55,
      ),
      boxShadow: HomeFunetSignature.depthChrome(
        strength: elevated ? 0.55 : 0.38,
      ),
    );
  }

  static BoxDecoration inviteMessageDecoration() {
    return BoxDecoration(
      color: inviteMessageFill,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: hairline, width: 0.5),
    );
  }

  static BoxDecoration inviteVoiceShellDecoration() {
    return BoxDecoration(
      color: searchFill,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: hairline, width: 0.55),
    );
  }

  /// Séparateur discret entre items (profils / invitations).
  static BoxDecoration itemHairline() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.transparent,
          hairline,
          hairlineAccent.withOpacity(0.28),
          hairline,
          Colors.transparent,
        ],
        stops: const [0.0, 0.2, 0.5, 0.8, 1.0],
      ),
    );
  }
}
