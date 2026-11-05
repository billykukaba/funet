import 'package:flutter/material.dart';
import 'package:funet/core/data/funet_published_content_store.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/models/home_short_clip.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/time/funet_relative_time.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';
import 'package:funet/features/home/presentation/feed/home_cinematic_feed.dart';
import 'package:funet/features/home/presentation/feed/home_feed_signals.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/tendance_fullscreen.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_visual_intelligence.dart';
import 'package:funet/features/home/presentation/widgets/home_horizontal_short_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_neon_frame.dart';
import 'package:funet/features/home/presentation/widgets/home_section_divider.dart';

/// Apparition douce d’une section Home (langage [HomeCinematicEntry]).
class HomeSectionAppear extends StatelessWidget {
  const HomeSectionAppear({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HomeCinematicEntry(
      offsetY: HomeCinematicFeed.entryOffsetY,
      child: child,
    );
  }
}

/// Enveloppe commune : respiration + chrome discret.
class HomePremiumSectionShell extends StatelessWidget {
  const HomePremiumSectionShell({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.primary = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    // Opacité stable — pas de rebuild scroll (lisibilité + perf).
    return HomeSectionAppear(
      child: Opacity(
        opacity: primary
            ? 1
            : HomePremiumSurfaces.secondaryChromeOpacity,
        child: Padding(
          padding:
              EdgeInsets.only(bottom: primary ? 8 : 4, top: primary ? 2 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              height: 1.2,
                              color: HomePremiumSurfaces.sectionTitle,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: FunetTypography.labelSmall(
                                color: HomePremiumSurfaces.metaMuted,
                              ).copyWith(
                                letterSpacing: 0.18,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
              child,
              const SizedBox(height: 2),
              const HomeSectionDivider(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// LIVE recommandés — rangée horizontale premium, masquée si vide.
class HomeRecommendedLivesSection extends StatelessWidget {
  const HomeRecommendedLivesSection({super.key});

  static List<LiveStream> livesForHome({HomeFeedSignals? signals}) {
    final resolved = signals ?? HomeFeedSignals.snapshot();
    final scored = LiveMockData.liveStreams.map((live) {
      var score = live.viewerCount / 20000;
      final handle = live.authorHandle.replaceFirst('@', '');
      if (resolved.favoriteAuthorNames.any(
        (n) =>
            n.toLowerCase().contains(handle.toLowerCase()) ||
            handle.toLowerCase().contains(n.toLowerCase()),
      )) {
        score += 2.2;
      }
      if (resolved.followingTargetIds.contains(live.authorHandle) ||
          resolved.followingTargetIds.contains(handle)) {
        score += 1.6;
      }
      score += (live.id.hashCode.abs() % 40) / 120;
      return (live: live, score: score);
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    // Mix pertinence + découverte (ne pas enfermer).
    final top = scored.take(4).map((e) => e.live).toList();
    final rest = scored.skip(4).map((e) => e.live).toList();
    rest.sort(
      (a, b) => (a.id.hashCode.abs() % 97).compareTo(b.id.hashCode.abs() % 97),
    );
    return [...top, ...rest.take(3)];
  }

  static bool get hasContent => LiveMockData.liveStreams.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final lives = livesForHome();
    if (lives.isEmpty) return const SizedBox.shrink();
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final cardW = wide ? 156.0 : 138.0;

    return HomePremiumSectionShell(
      title: 'LIVE recommandés',
      subtitle: 'En direct · sélection intelligente',
      primary: true,
      child: SizedBox(
        height: 132,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: lives.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final live = lives[index];
            return _LiveRecoCard(live: live, width: cardW);
          },
        ),
      ),
    );
  }
}

class _LiveRecoCard extends StatelessWidget {
  const _LiveRecoCard({required this.live, required this.width});

  final LiveStream live;
  final double width;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: () => LiveViewPage.open(context, live),
      scale: 0.98,
      child: HomePublicationNeonFrame(
        intensity: HomeFunetSignature.glowInteractive.clamp(0.0, 0.28),
        depthStrength: 0.96,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    (14 - 0.55).clamp(8.0, 14.0).toDouble(),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        live.mediaUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: HomePremiumSurfaces.mediaWell,
                        ),
                      ),
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.38),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: FunetColorRoles.liveState.withOpacity(0.58),
                              width: 0.55,
                            ),
                          ),
                          child: Text(
                            'LIVE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: FunetColorRoles.liveState.withOpacity(0.95),
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundImage: NetworkImage(live.authorAvatar),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 1,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(
                                    FunetAppearance.instance.isDark
                                        ? 0.08
                                        : 0.05,
                                  ),
                                  Colors.transparent,
                                ],
                                stops: const [0.08, 0.5, 0.92],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
                color: HomePremiumSurfaces.floatingStrong,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      live.authorHandle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelSmall(
                        color: FunetColorRoles.textPrimary.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      live.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: HomePremiumSurfaces.metaMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// SHORT LIVE — rail horizontal premium.
class HomeShortLiveSection extends StatelessWidget {
  const HomeShortLiveSection({super.key});

  static bool get hasContent =>
      FunetPublishedContentStore.instance.shortLives.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final clips = FunetPublishedContentStore.instance.shortLives;
    if (clips.isEmpty) return const SizedBox.shrink();
    final metrics = HomeHorizontalShortRail.metricsFor(context);

    return HomePremiumSectionShell(
      title: 'SHORT LIVE',
      subtitle: 'Moments forts des directs',
      primary: true,
      child: HomeHorizontalShortRail(
        clips: clips,
        itemWidth: metrics.width,
        itemHeight: metrics.height,
      ),
    );
  }
}

/// Vidéos Flow courtes — même langage, type distinct.
class HomeFlowShortsSection extends StatelessWidget {
  const HomeFlowShortsSection({super.key});

  static bool get hasContent =>
      FunetPublishedContentStore.instance.flowShorts.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final clips = FunetPublishedContentStore.instance.flowShorts;
    if (clips.isEmpty) return const SizedBox.shrink();
    final metrics = HomeHorizontalShortRail.metricsFor(context);

    return HomePremiumSectionShell(
      title: 'Flow',
      subtitle: 'Vidéos courtes',
      primary: true,
      child: HomeHorizontalShortRail(
        clips: clips,
        itemWidth: metrics.width,
        itemHeight: metrics.height,
      ),
    );
  }
}

/// Annonces courtes — étoile + commentaire uniquement (via rail existant).
class HomeAnnouncementsSection extends StatelessWidget {
  const HomeAnnouncementsSection({super.key});

  static bool get hasContent =>
      FunetPublishedContentStore.instance.announcements.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final clips = FunetPublishedContentStore.instance.announcements;
    if (clips.isEmpty) return const SizedBox.shrink();
    final metrics = HomeHorizontalShortRail.metricsFor(context);

    return HomePremiumSectionShell(
      title: 'Annonces',
      subtitle: 'Lancements & rendez-vous',
      child: HomeHorizontalShortRail(
        clips: clips,
        itemWidth: metrics.width * 0.92,
        itemHeight: metrics.height * 0.92,
      ),
    );
  }
}

/// FUNET MOMENT — sélection éditoriale depuis données déjà présentes.
class HomeFunetMomentSection extends StatelessWidget {
  const HomeFunetMomentSection({super.key});

  static List<_FunetMomentItem> _momentsForHome() {
    final store = FunetPublishedContentStore.instance;
    final items = <_FunetMomentItem>[];

    for (final clip in store.shortLives.take(3)) {
      items.add(
        _FunetMomentItem(
          id: 'moment-sl-${clip.id}',
          title: clip.caption,
          author: clip.author,
          previewUrl: clip.mediaUrl,
          typeLabel: 'SHORT LIVE',
          at: clip.resolvedPublishedAt,
          clip: clip,
        ),
      );
    }
    for (final post in store.pastLives.take(2)) {
      items.add(
        _FunetMomentItem(
          id: 'moment-pl-${post.id}',
          title: post.caption,
          author: post.authorName,
          previewUrl: post.mediaUrl,
          typeLabel: 'LIVE PASSÉ',
          at: post.resolvedPublishedAt,
          publication: post,
        ),
      );
    }
    final rising = TendanceMockData.filteredTopics(
      category: TendanceCategory.all,
      period: TendancePeriod.now,
      geo: TendanceGeoScope.world,
    ).where(
      (t) =>
          t.momentum == TendanceMomentum.strongRise ||
          t.momentum == TendanceMomentum.rising,
    );
    for (final topic in rising.take(2)) {
      items.add(
        _FunetMomentItem(
          id: 'moment-td-${topic.id}',
          title: topic.title,
          author: topic.publicationsLabel,
          previewUrl: topic.mediaUrl ?? '',
          typeLabel: 'TENDANCE',
          at: null,
          topic: topic,
        ),
      );
    }
    return items.take(6).toList(growable: false);
  }

  static bool get hasContent => _momentsForHome().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final moments = _momentsForHome();
    if (moments.isEmpty) return const SizedBox.shrink();
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final cardW = wide ? 178.0 : 156.0;

    return HomePremiumSectionShell(
      title: 'FUNET MOMENT',
      subtitle: 'Sélection du réseau',
      primary: true,
      child: SizedBox(
        height: 148,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: moments.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            return _MomentCard(item: moments[index], width: cardW);
          },
        ),
      ),
    );
  }
}

class _FunetMomentItem {
  const _FunetMomentItem({
    required this.id,
    required this.title,
    required this.author,
    required this.previewUrl,
    required this.typeLabel,
    required this.at,
    this.clip,
    this.publication,
    this.topic,
  });

  final String id;
  final String title;
  final String author;
  final String previewUrl;
  final String typeLabel;
  final DateTime? at;
  final HomeShortClip? clip;
  final Publication? publication;
  final TendanceTopic? topic;
}

class _MomentCard extends StatelessWidget {
  const _MomentCard({required this.item, required this.width});

  final _FunetMomentItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    final time = item.at == null ? null : FunetRelativeTime.format(item.at!);
    final neonRaw = switch (item.typeLabel) {
      'LIVE PASSÉ' => HomeVisualIntelligence.tokensForKind(
          HomeVisualKind.livePast,
        ).neonIntensity,
      'SHORT LIVE' => HomeFunetSignature.momentNeonLift(
          HomeVisualIntelligence.tokensForKind(
            HomeVisualKind.shortLive,
          ).neonIntensity,
        ),
      _ => HomeVisualIntelligence.tokensForKind(
          HomeVisualKind.discovert,
        ).neonIntensity,
    };
    final dark = FunetAppearance.instance.isDark;

    return FunetPressable(
      onTap: () {
        if (item.topic != null) {
          TendanceFullscreen.open(context);
        }
      },
      scale: 0.98,
      child: HomePublicationNeonFrame(
        intensity: neonRaw.clamp(0.0, 0.28),
        depthStrength: 0.96,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width,
          decoration: HomePremiumSurfaces.floatingDecoration(opacityFactor: 0.95),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    (14 - 0.55).clamp(8.0, 14.0).toDouble(),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (item.previewUrl.isNotEmpty)
                        Image.network(
                          item.previewUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => ColoredBox(
                            color: HomePremiumSurfaces.mediaWell,
                          ),
                        )
                      else
                        ColoredBox(color: HomePremiumSurfaces.mediaWell),
                      Positioned(
                        left: 8,
                        top: 8,
                        child: Text(
                          item.typeLabel,
                          style: FunetTypography.labelSmall(
                            color: item.typeLabel == 'LIVE PASSÉ'
                                ? FunetColorRoles.activeIndicator
                                    .withOpacity(0.62)
                                : Colors.white.withOpacity(0.86),
                          ).copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.75,
                            shadows: const [
                              Shadow(blurRadius: 4, color: Color(0x8A000000)),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 1,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(dark ? 0.08 : 0.05),
                                  Colors.transparent,
                                ],
                                stops: const [0.08, 0.5, 0.92],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelMedium(),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      time == null ? item.author : '${item.author} · $time',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: HomePremiumSurfaces.metaMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Actions À venir : favori / consultation (stores & UI déjà présents).
class HomeUpcomingActionsRow extends StatelessWidget {
  const HomeUpcomingActionsRow({
    super.key,
    required this.clip,
  });

  final HomeShortClip clip;

  @override
  Widget build(BuildContext context) {
    final saved = DiscovertFavoritesStore.isSaved(clip.id);
    return Row(
      children: [
        FunetPressable(
          onTap: () {
            DiscovertFavoritesStore.toggleFromIds(
              id: clip.id,
              title: clip.caption,
              caption: clip.caption,
              mediaUrl: clip.mediaUrl,
              authorName: clip.authorUsername,
            );
          },
          child: Icon(
            saved ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 18,
            color: saved
                ? const Color(0xFFFFD54F)
                : FunetColorRoles.neutralIcon,
          ),
        ),
        const SizedBox(width: 10),
        FunetPressable(
          onTap: () => AlertesFullscreen.open(context),
          child: Text(
            'Voir',
            style: FunetTypography.labelSmall(
              color: FunetColorRoles.activeIndicator,
            ),
          ),
        ),
      ],
    );
  }
}
