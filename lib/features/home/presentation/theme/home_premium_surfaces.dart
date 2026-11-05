import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/features/home/presentation/theme/home_content_scale.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Surfaces / accents visuels Home — Light Luxury & Midnight Luxury.
///
/// Ne remplace pas le thème global ; complète le rendu Home.
/// Tokens partagés pour unifier Photo / FuTexte / Video / Discovert.
/// Signature : [HomeFunetSignature] (DEPTH · GLASS · GLOW · FOCUS).
abstract final class HomePremiumSurfaces {
  /// Fond canvas Home (thème actif).
  static Color get canvas => HomeFunetSignature.blackBackground;

  /// Surface flottante (digest, chrome) — semi-transparent.
  static Color get floating => FunetAppearance.instance.isDark
      ? const Color(0xB30A0A0C)
      : const Color(0xF2FFFDF9);

  /// Surface un peu plus présente.
  static Color get floatingStrong => FunetAppearance.instance.isDark
      ? const Color(0xCC101014)
      : const Color(0xEBF7F6F2);

  /// Bordure hairline claire — presque invisible.
  static Color get hairline => FunetAppearance.instance.isDark
      ? const Color(0x14FFFFFF)
      : const Color(0x14000000);

  /// Bordure avec accent bleu discret.
  static const Color hairlineAccent = Color(0x2A00A3FF);

  // —— Famille publications (réactions / profondeur / glow) ——

  /// Cercle réaction — micro-glass Signature (instrument de précision).
  static Color get reactionCircleFill => HomeFunetSignature.microGlassFill;

  /// Bordure cercle réaction — quasi invisible au repos.
  static Color get reactionCircleBorder => HomeFunetSignature.microGlassBorder;

  /// Intensité néon au repos — cadre discret, contenu = héros.
  static const double neonRest = HomeFunetSignature.glowRest;

  /// Discovert : légèrement plus présent (personnalité « découverte »).
  static const double neonDiscover = 0.26;

  /// FuTexte éditorial : un cran plus soft.
  static const double neonEditorial = 0.20;

  /// Espace bas de carte publication.
  static const double cardBottomGap = 8;

  /// Meta → média — respiration Creator → Contenu.
  static const double metaToMediaGap = 10;

  /// Meta → corps FuTexte (éditorial, un peu plus d’air).
  static const double futexteMetaToBodyGap = 14;

  /// Média → réactions (séparateur haut).
  static const double mediaToReactionsGap = 16;

  /// Séparateur → cluster réactions.
  static const double reactionsSeparatorBottom = 14;

  /// Taille cercle réactions feed (Photo / Fusion / FuTexte large).
  static const double reactionButtonSize = 46;

  /// Taille cercle réactions feed étroit.
  static const double reactionButtonSizeNarrow = 44;

  /// Espacement entre cercles (horizontal).
  static const double reactionSpacing = 14;

  static const double reactionSpacingNarrow = 12;

  /// Cercles réactions rails Short Live / Flow (carte active).
  static const double reactionButtonSizeRail = 42;

  static const double reactionSpacingRail = 8;

  /// Caption sous Creator Bar (hors FuTexte corps).
  static const double authorCaptionSize = 14.5;

  /// Compteur vues — secondaire.
  static const double viewsLabelSize = 12;

  /// Surface publication (strate entre canvas et média).
  static Color get publicationSurface => HomeFunetSignature.blackSurface;

  /// Ombre de profondeur média — Signature DEPTH galerie.
  static List<BoxShadow> mediaDepth({double strength = 1}) {
    return HomeFunetSignature.depthMedia(strength: strength);
  }

  /// Fond derrière le média (séparation douce du canvas).
  static Color get mediaWell => HomeFunetSignature.blackMedia;

  /// Contour FUNET au repos (formule alignée [HomePublicationNeonFrame]).
  static Color neonBorderColor(double intensity) {
    return HomeFunetSignature.glowBorder(intensity);
  }

  /// Glass secondaire — digest / sections (pas de blur feed).
  static BoxDecoration floatingDecoration({
    BorderRadius? radius,
    bool accentBorder = false,
    double opacityFactor = 1,
  }) {
    return HomeFunetSignature.secondaryGlass(
      radius: radius,
      accentBorder: accentBorder,
      opacityFactor: opacityFactor,
    );
  }

  static Color get sectionTitle =>
      FunetColorRoles.textPrimary.withOpacity(0.86);

  /// Meta secondaire — jamais rivale du contenu.
  static Color get metaMuted => FunetColorRoles.textMuted.withOpacity(0.86);

  /// Label de type (PHOTO / VIDEO / …).
  static Color get typeLabel => FunetColorRoles.textSecondary.withOpacity(0.78);

  /// Nom auteur — hiérarchie commune.
  static Color get authorName => FunetColorRoles.textPrimary.withOpacity(0.98);

  /// Handle auteur — secondaire.
  static Color get authorHandle => FunetColorRoles.textSecondary.withOpacity(0.82);

  /// Caption sous auteur.
  static Color get authorCaption => FunetColorRoles.textPrimary.withOpacity(0.82);

  /// Corps FuTexte — lecture primaire, jamais rivale du média.
  static Color get futexteBody => FunetColorRoles.textPrimary.withOpacity(0.92);

  /// Espace entre publications — isole le héros contenu.
  static const double feedPostGap = HomeContentScale.feedPostGap;

  /// Espace sous sections horizontales (secondaires).
  static const double feedSectionGap = 16;

  /// Padding horizontal feed (mobile) — marges symétriques réduites.
  static const double feedPadNarrow = HomeContentScale.feedPadNarrow;

  /// Padding horizontal feed (desktop) — espace négatif élégant.
  static const double feedPadWide = HomeContentScale.feedPadWide;

  /// Avatar créateur Home — lisible, proportionné au média.
  static const double authorAvatarSize = 48;

  /// Nom créateur.
  static const double authorNameSize = 17.5;

  /// Handle créateur.
  static const double authorHandleSize = 13.5;

  /// Gap avatar → colonne nom/handle.
  static const double authorAvatarGap = 12;

  /// Label type (PHOTO / VIDEO / …).
  static const double metaLabelSize = 10;

  /// Date / contexte.
  static const double metaTimeSize = 11;

  // —— FuTexte éditorial (HOME) ——

  /// Largeur max de lecture desktop.
  static const double futexteReadingMax = 520;

  /// Corps FuTexte — mobile.
  static const double futexteBodySizeNarrow = 16.5;

  /// Corps FuTexte — large.
  static const double futexteBodySizeWide = 17;

  /// Line-height FuTexte.
  static const double futexteBodyHeight = 1.62;

  /// Gap entre paragraphes existants.
  static const double futexteParagraphGap = 14;

  /// Padding interne surface FuTexte.
  static const double futextePadNarrow = 16;

  static const double futextePadWide = 20;

  /// Chrome secondaire (Stories, sections, digest) — Signature FOCUS.
  static const double secondaryChromeOpacity =
      HomeFunetSignature.focusSecondary;

  /// Header flottant — Primary Glass Signature.
  static BoxDecoration headerDecoration({BorderRadius? radius}) {
    return HomeFunetSignature.primaryGlass(radius: radius);
  }

  /// Séparateur Home — guide l’œil, ne découpe pas.
  static BoxDecoration sectionHairline() {
    final dark = FunetAppearance.instance.isDark;
    final blue = FunetColorRoles.activeIndicator.withOpacity(dark ? 0.040 : 0.026);
    final mid = FunetColorRoles.textPrimary.withOpacity(dark ? 0.045 : 0.08);
    return BoxDecoration(
      borderRadius: BorderRadius.circular(1),
      gradient: LinearGradient(
        colors: [
          Colors.transparent,
          blue,
          mid,
          blue,
          Colors.transparent,
        ],
        stops: const [0.0, 0.22, 0.5, 0.78, 1.0],
      ),
    );
  }
}
