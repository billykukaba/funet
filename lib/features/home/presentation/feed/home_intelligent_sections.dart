import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/feed/home_cinematic_feed.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/tendance_fullscreen.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/widgets/home_section_divider.dart';

/// Pill « Nouvelles publications » — overlay, sans repositionner le feed.
class HomeNewPostsPill extends StatelessWidget {
  const HomeNewPostsPill({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final label = count == 1
        ? 'Nouvelles publications'
        : '$count nouvelles publications';

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: FunetPressable(
          onTap: onTap,
          scale: 0.97,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: HomePremiumSurfaces.floatingDecoration(
              radius: BorderRadius.circular(24),
              accentBorder: true,
              // Plancher lisible — indépendant du chrome scroll (perf).
              opacityFactor: 0.92,
            ),
            child: Text(
              label,
              style: FunetTypography.labelMedium(
                color: FunetColorRoles.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Petite section Tendance horizontale intégrée au Home.
class HomeTendanceRailSection extends StatelessWidget {
  const HomeTendanceRailSection({super.key});

  /// Mélange tendances « pour vous » + générales (découverte).
  static List<TendanceTopic> topicsForHome() {
    final forYou = TendanceMockData.filteredTopics(
      category: TendanceCategory.all,
      period: TendancePeriod.now,
      geo: TendanceGeoScope.forYou,
    );
    final general = TendanceMockData.filteredTopics(
      category: TendanceCategory.all,
      period: TendancePeriod.now,
      geo: TendanceGeoScope.world,
    );
    final seen = <String>{};
    final mixed = <TendanceTopic>[];
    final maxLen =
        forYou.length > general.length ? forYou.length : general.length;
    for (var i = 0; i < maxLen && mixed.length < 8; i++) {
      if (i < forYou.length && seen.add(forYou[i].id)) {
        mixed.add(forYou[i]);
      }
      if (mixed.length >= 8) break;
      if (i < general.length && seen.add(general[i].id)) {
        mixed.add(general[i]);
      }
    }
    return mixed;
  }

  @override
  Widget build(BuildContext context) {
    final topics = topicsForHome();
    if (topics.isEmpty) return const SizedBox.shrink();

    return HomeCinematicEntry(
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
                        'Tendance',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          height: 1.2,
                          color: HomePremiumSurfaces.sectionTitle,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pour vous · découverte',
                        style: FunetTypography.labelSmall(
                          color: HomePremiumSurfaces.metaMuted,
                        ).copyWith(
                          letterSpacing: 0.18,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                FunetPressable(
                  onTap: () => TendanceFullscreen.open(context),
                  child: Text(
                    'Voir tout',
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.activeIndicator,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: topics.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final topic = topics[index];
                return _TendanceChip(
                  topic: topic,
                  onTap: () => TendanceFullscreen.open(context),
                );
              },
            ),
          ),
          const HomeSectionDivider(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          ),
        ],
      ),
    );
  }
}

class _TendanceChip extends StatelessWidget {
  const _TendanceChip({required this.topic, required this.onTap});

  final TendanceTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final momentum = TendanceMockData.momentumLabel(topic.momentum);
    return Semantics(
      button: true,
      label: 'Tendance ${topic.title}, $momentum',
      child: FunetPressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: 168,
        padding: const EdgeInsets.all(12),
        decoration: HomePremiumSurfaces.floatingDecoration(
          opacityFactor: 0.95,
          accentBorder: topic.momentum == TendanceMomentum.strongRise ||
              topic.momentum == TendanceMomentum.rising,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '#${topic.rank} · ${topic.title}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: FunetTypography.labelMedium(),
            ),
            const Spacer(),
            Text(
              '$momentum · ${topic.publicationsLabel}',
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
    ),
    );
  }
}

/// Contenu à venir (événements / lives programmés) — masqué si vide.
/// Les annonces vidéo courtes ont leur section dédiée (Prompt 3).
class HomeUpcomingSection extends StatelessWidget {
  const HomeUpcomingSection({super.key});

  static bool get hasContent {
    return HomeMockData.notifications.any(
      (n) =>
          n.category == AlertCategory.liveAnnouncements ||
          n.category == AlertCategory.discovertEvents,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!hasContent) return const SizedBox.shrink();
    final alerts = HomeMockData.notifications
        .where(
          (n) =>
              n.category == AlertCategory.liveAnnouncements ||
              n.category == AlertCategory.discovertEvents,
        )
        .take(6)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'À venir',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  height: 1.2,
                  color: HomePremiumSurfaces.sectionTitle,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Lives · événements · rendez-vous',
                style: FunetTypography.labelSmall(
                  color: HomePremiumSurfaces.metaMuted,
                ).copyWith(
                  letterSpacing: 0.18,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final n = alerts[index];
              return Container(
                width: 210,
                padding: const EdgeInsets.all(12),
                decoration: HomePremiumSurfaces.floatingDecoration(
                  opacityFactor: 0.95,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelMedium(),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: HomePremiumSurfaces.metaMuted,
                        ),
                      ),
                    ),
                    Row(
                      children: [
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
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const HomeSectionDivider(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        ),
      ],
    );
  }
}
