import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_badge_kind.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';

/// Familles d’ambiance Visual Intelligence (Home uniquement).
///
/// ~90 % identité FUNET commune · ~10 % variation ressentie, non thématique.
enum HomeVisualKind {
  base,
  photo,
  video,
  futexte,
  discovert,
  livePast,
  shortLive,
  announcement,
}

/// Tokens d’ambiance légers — pas de palette alternative.
class HomeVisualTokens {
  const HomeVisualTokens({
    required this.kind,
    required this.ambientIntensity,
    required this.depthIntensity,
    required this.accentIntensity,
    required this.neonIntensity,
    required this.chromeOpacity,
  });

  final HomeVisualKind kind;

  /// Intensité du voile ambient (0–1), très faible.
  final double ambientIntensity;

  /// Multiplicateur profondeur média (~0.85–1.15).
  final double depthIntensity;

  /// Intensité accent bleu FUNET (0–1).
  final double accentIntensity;

  /// Intensité contour néon (alignée [HomePremiumSurfaces]).
  final double neonIntensity;

  /// Opacité chrome secondaire autour du contenu (0–1).
  final double chromeOpacity;

  static const HomeVisualTokens base = HomeVisualTokens(
    kind: HomeVisualKind.base,
    ambientIntensity: 0.55,
    depthIntensity: 1.0,
    accentIntensity: 0.42,
    neonIntensity: HomePremiumSurfaces.neonRest,
    chromeOpacity: 0.92,
  );

  // Néon repos ≈ invisible · variations relatives = identité type.
  static const HomeVisualTokens photo = HomeVisualTokens(
    kind: HomeVisualKind.photo,
    ambientIntensity: 0.44,
    depthIntensity: 1.14,
    accentIntensity: 0.30,
    neonIntensity: 0.24,
    chromeOpacity: 0.90,
  );

  static const HomeVisualTokens video = HomeVisualTokens(
    kind: HomeVisualKind.video,
    ambientIntensity: 0.52,
    depthIntensity: 1.10,
    accentIntensity: 0.28,
    neonIntensity: 0.22,
    chromeOpacity: 0.88,
  );

  static const HomeVisualTokens futexte = HomeVisualTokens(
    kind: HomeVisualKind.futexte,
    ambientIntensity: 0.32,
    depthIntensity: 0.74,
    accentIntensity: 0.22,
    neonIntensity: HomePremiumSurfaces.neonEditorial,
    chromeOpacity: 0.96,
  );

  static const HomeVisualTokens discovert = HomeVisualTokens(
    kind: HomeVisualKind.discovert,
    ambientIntensity: 0.54,
    depthIntensity: 1.05,
    accentIntensity: 0.42,
    neonIntensity: HomePremiumSurfaces.neonDiscover,
    chromeOpacity: 0.90,
  );

  static const HomeVisualTokens livePast = HomeVisualTokens(
    kind: HomeVisualKind.livePast,
    ambientIntensity: 0.48,
    depthIntensity: 1.04,
    accentIntensity: 0.30,
    neonIntensity: 0.26,
    chromeOpacity: 0.88,
  );

  static const HomeVisualTokens shortLive = HomeVisualTokens(
    kind: HomeVisualKind.shortLive,
    ambientIntensity: 0.56,
    depthIntensity: 1.08,
    accentIntensity: 0.40,
    neonIntensity: 0.30,
    chromeOpacity: 0.88,
  );

  static const HomeVisualTokens announcement = HomeVisualTokens(
    kind: HomeVisualKind.announcement,
    ambientIntensity: 0.50,
    depthIntensity: 1.02,
    accentIntensity: 0.38,
    neonIntensity: 0.28,
    chromeOpacity: 0.95,
  );
}

/// Résolution Visual Intelligence — données déjà présentes (type / badge).
abstract final class HomeVisualIntelligence {
  static HomeVisualKind kindFor(Publication post) {
    final badge = post.resolvedBadgeKind;
    switch (badge) {
      case PublicationBadgeKind.livePast:
        return HomeVisualKind.livePast;
      case PublicationBadgeKind.shortLive:
        return HomeVisualKind.shortLive;
      case PublicationBadgeKind.announcement:
        return HomeVisualKind.announcement;
      case PublicationBadgeKind.flow:
        return HomeVisualKind.shortLive;
      case PublicationBadgeKind.video:
        return HomeVisualKind.video;
      case PublicationBadgeKind.photo:
        return HomeVisualKind.photo;
      case PublicationBadgeKind.futext:
        return HomeVisualKind.futexte;
      case PublicationBadgeKind.discovert:
        return HomeVisualKind.discovert;
    }
  }

  /// Fallback layout si le badge ne suffit pas (fusion photo, etc.).
  static HomeVisualKind kindForLayout(HomeExploreLayoutKind layout) {
    return switch (layout) {
      HomeExploreLayoutKind.photo ||
      HomeExploreLayoutKind.photoFusion =>
        HomeVisualKind.photo,
      HomeExploreLayoutKind.longVideo => HomeVisualKind.video,
      HomeExploreLayoutKind.fuWrite => HomeVisualKind.futexte,
      HomeExploreLayoutKind.discovert => HomeVisualKind.discovert,
    };
  }

  static HomeVisualTokens tokensFor(Publication post) {
    final fromBadge = kindFor(post);
    // Fusion photo : badge PHOTO mais layout fusion — privilégier photo.
    final layout = HomeExploreLayout.kindFor(post);
    final kind = layout == HomeExploreLayoutKind.photoFusion
        ? HomeVisualKind.photo
        : fromBadge;
    return tokensForKind(kind);
  }

  static HomeVisualTokens tokensForKind(HomeVisualKind kind) {
    return switch (kind) {
      HomeVisualKind.base => HomeVisualTokens.base,
      HomeVisualKind.photo => HomeVisualTokens.photo,
      HomeVisualKind.video => HomeVisualTokens.video,
      HomeVisualKind.futexte => HomeVisualTokens.futexte,
      HomeVisualKind.discovert => HomeVisualTokens.discovert,
      HomeVisualKind.livePast => HomeVisualTokens.livePast,
      HomeVisualKind.shortLive => HomeVisualTokens.shortLive,
      HomeVisualKind.announcement => HomeVisualTokens.announcement,
    };
  }
}
