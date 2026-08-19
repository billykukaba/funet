import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_ranking_nav_icon.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/core/widgets/funet_tendance_icon.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/widgets/home_sub_feature_bar.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';

/// Navigation interne légère de Découvrir.
enum DiscoverSection {
  forYou,
  tendance,
  classement,
  creators,
  lives,
  events,
  fusions,
  diversity,
}

/// Page principale Découvrir — exploration structurée, sans surcharge.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  DiscoverSection _section = DiscoverSection.forYou;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.home,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 16 : 20,
                  12,
                  compact ? 16 : 20,
                  4,
                ),
                child: Row(
                  children: [
                    FunetIcon(
                      FunetSymbols.publicGlobe,
                      size: compact ? 22 : 24,
                      color: FunetColorRoles.activeIndicator,
                      filled: true,
                    ),
                    const SizedBox(width: 10),
                    Text('Découvrir', style: FunetTypography.titleLarge()),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 12 : 16,
                  8,
                  compact ? 12 : 16,
                  0,
                ),
                child: _DiscoverNavBar(
                  section: _section,
                  onChanged: (s) => setState(() => _section = s),
                ),
              ),
              const FunetHairline(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: FunetMotion.duration(context, FunetMotion.medium),
                  switchInCurve: FunetMotion.curve(context),
                  switchOutCurve:
                      FunetMotion.curve(context, FunetMotion.exitCurve),
                  child: KeyedSubtree(
                    key: ValueKey(_section),
                    child: switch (_section) {
                      DiscoverSection.forYou => const _DiscoverForYouPanel(),
                      DiscoverSection.tendance => const HomeTendancePanel(),
                      DiscoverSection.classement =>
                        const HomeClassementPanel(),
                      DiscoverSection.creators => const _CreatorsPanel(),
                      DiscoverSection.lives => const _LivesPanel(),
                      DiscoverSection.events => const _EventsPanel(),
                      DiscoverSection.fusions => const _PublicFusionsPanel(),
                      DiscoverSection.diversity => const _DiversityPanel(),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverNavBar extends StatelessWidget {
  const _DiscoverNavBar({
    required this.section,
    required this.onChanged,
  });

  final DiscoverSection section;
  final ValueChanged<DiscoverSection> onChanged;

  static const _items = <(DiscoverSection, String)>[
    (DiscoverSection.forYou, 'À découvrir'),
    (DiscoverSection.tendance, 'Tendance'),
    (DiscoverSection.classement, 'Classement'),
    (DiscoverSection.creators, 'Créateurs'),
    (DiscoverSection.lives, 'Lives'),
    (DiscoverSection.events, 'Événements'),
    (DiscoverSection.fusions, 'Fusions'),
    (DiscoverSection.diversity, 'Diversité'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (sec, label) = _items[i];
          final selected = section == sec;
          return _NavChip(
            label: label,
            selected: selected,
            icon: _iconFor(sec, selected),
            onTap: () => onChanged(sec),
          );
        },
      ),
    );
  }

  Widget _iconFor(DiscoverSection sec, bool selected) {
    final color = selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIconColor;
    return switch (sec) {
      DiscoverSection.tendance => FunetTendanceIcon(
          size: 16,
          filled: selected,
          color: color,
        ),
      DiscoverSection.forYou => FunetIcon(FunetSymbols.explore, size: 16, color: color),
      DiscoverSection.classement => FunetRankingNavIcon(
          size: 16,
          selected: selected,
          color: color,
        ),
      DiscoverSection.creators =>
        FunetIcon(FunetSymbols.personAdd, size: 16, color: color),
      DiscoverSection.lives =>
        FunetIcon(FunetSymbols.live, size: 16, color: color),
      DiscoverSection.events =>
        FunetIcon(FunetSymbols.event, size: 16, color: color),
      DiscoverSection.fusions =>
        FunetIcon(FunetSymbols.fusion, size: 16, color: color),
      DiscoverSection.diversity =>
        FunetIcon(FunetSymbols.publicGlobe, size: 16, color: color),
    };
  }
}

class _NavChip extends StatelessWidget {
  const _NavChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIndicator;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: FunetMotion.duration(context, FunetMotion.fast),
          curve: FunetMotion.curve(context),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? FunetColorRoles.brandAccentSoft
                : FunetSurfaces.translucent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? FunetColorRoles.activeIndicator.withOpacity(0.35)
                  : FunetSurfaces.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Text(
                label,
                style: FunetTypography.labelMedium(
                  color: color,
                ).copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverForYouPanel extends StatelessWidget {
  const _DiscoverForYouPanel();

  @override
  Widget build(BuildContext context) {
    final creators = [
      ...AbonnerMockData.discover,
      ...AbonnerMockData.trending,
    ];
    final lives = LiveMockData.liveStreams.take(4).toList();
    const events = TendanceMockData.events;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const FunetSectionHeader(
          title: 'Créateurs à suivre',
          padding: EdgeInsets.only(bottom: 10),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: creators.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _CreatorCard(user: creators[i]),
          ),
        ),
        const SizedBox(height: FunetSpacing.l),
        const FunetSectionHeader(
          title: 'Lives du moment',
          padding: EdgeInsets.only(bottom: 10),
        ),
        for (final live in lives)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _LiveTile(streamId: live.id),
          ),
        const SizedBox(height: FunetSpacing.m),
        const FunetSectionHeader(
          title: 'Événements',
          padding: EdgeInsets.only(bottom: 10),
        ),
        for (final e in events)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _EventCard(event: e),
          ),
      ],
    );
  }
}

class _CreatorsPanel extends StatelessWidget {
  const _CreatorsPanel();

  @override
  Widget build(BuildContext context) {
    final users = [
      ...AbonnerMockData.suggested,
      ...AbonnerMockData.discover,
      ...AbonnerMockData.trending,
    ];
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _CreatorRow(user: users[i]),
    );
  }
}

class _LivesPanel extends StatelessWidget {
  const _LivesPanel();

  @override
  Widget build(BuildContext context) {
    final lives = LiveMockData.liveStreams;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: lives.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _LiveTile(streamId: lives[i].id),
    );
  }
}

class _EventsPanel extends StatelessWidget {
  const _EventsPanel();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: TendanceMockData.events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _EventCard(event: TendanceMockData.events[i]),
    );
  }
}

class _PublicFusionsPanel extends StatelessWidget {
  const _PublicFusionsPanel();

  static const _items = [
    ('Fusion design critique', '4 participants · Ouverte', 'FUS-4821'),
    ('Session créateurs FR', '6 participants · Ouverte', 'FUS-9910'),
    ('Late night vocal', '2 participants · Ouverte', 'FUS-2204'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final item = _items[i];
        return FunetCard(
          pressable: true,
          onTap: () => FusionSetupPage.open(context, joinCode: item.$3),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: FunetSurfaces.panelDecoration(
                  radius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: FunetIcon(
                    FunetSymbols.fusion,
                    color: FunetColorRoles.activeIndicator,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.$1, style: FunetTypography.labelLarge()),
                    Text(item.$2, style: FunetTypography.labelSmall()),
                  ],
                ),
              ),
              Text(
                'Rejoindre',
                style: FunetTypography.labelMedium(
                  color: FunetColorRoles.activeIndicator,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DiversityPanel extends StatelessWidget {
  const _DiversityPanel();

  static const _regions = [
    ('Afrique', 'Tendances locales · Lagos, Nairobi, Kinshasa'),
    ('Europe', 'Paris, Berlin, Madrid'),
    ('Amériques', 'São Paulo, New York, Montréal'),
    ('Asie', 'Tokyo, Seoul, Jakarta'),
  ];

  static const _cities = [
    ('Kinshasa', 'RD Congo'),
    ('Paris', 'France'),
    ('Accra', 'Ghana'),
    ('Toronto', 'Canada'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const FunetSectionHeader(
          title: 'Continents & régions',
          padding: EdgeInsets.only(bottom: 10),
        ),
        for (final r in _regions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FunetCard(
              child: Row(
                children: [
                  FunetIcon(
                    FunetSymbols.publicGlobe,
                    color: FunetColorRoles.activeIndicator,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.$1, style: FunetTypography.labelLarge()),
                        Text(r.$2, style: FunetTypography.labelSmall()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: FunetSpacing.m),
        const FunetSectionHeader(
          title: 'Villes',
          padding: EdgeInsets.only(bottom: 10),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in _cities)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: FunetSurfaces.panelDecoration(
                  radius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.$1, style: FunetTypography.labelLarge()),
                    Text(c.$2, style: FunetTypography.labelSmall()),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: FunetSpacing.l),
        Text(
          'Explorez par géographie sans quitter Découvrir — '
          'les flux Tendance & Classement restent disponibles.',
          style: FunetTypography.bodySmall(),
        ),
      ],
    );
  }
}

class _CreatorCard extends StatelessWidget {
  const _CreatorCard({required this.user});

  final SuggestedUser user;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: FunetCard(
        pressable: true,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        onTap: () => _openCreator(context, user.username),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: NetworkImage(user.avatarUrl),
            ),
            const SizedBox(height: 8),
            Text(
              user.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FunetTypography.labelMedium(),
            ),
            Text(
              user.country,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FunetTypography.labelSmall(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorRow extends StatelessWidget {
  const _CreatorRow({required this.user});

  final SuggestedUser user;

  @override
  Widget build(BuildContext context) {
    return FunetCard(
      pressable: true,
      onTap: () => _openCreator(context, user.username),
      child: Row(
        children: [
          CircleAvatar(backgroundImage: NetworkImage(user.avatarUrl)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.username, style: FunetTypography.labelLarge()),
                Text(
                  '${user.country}'
                  '${user.mutualFriends > 0 ? ' · ${user.mutualFriends} en commun' : ''}',
                  style: FunetTypography.labelSmall(),
                ),
              ],
            ),
          ),
          FunetIcon(
            FunetSymbols.personAdd,
            color: FunetColorRoles.activeIndicator,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _LiveTile extends StatelessWidget {
  const _LiveTile({required this.streamId});

  final String streamId;

  @override
  Widget build(BuildContext context) {
    final live = LiveMockData.liveStreams.firstWhere((s) => s.id == streamId);
    return FunetCard(
      pressable: true,
      padding: EdgeInsets.zero,
      onTap: () => LiveViewPage.open(context, live),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(14),
            ),
            child: Image.network(
              live.mediaUrl,
              width: 96,
              height: 72,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    live.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FunetTypography.labelLarge(),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@${live.authorHandle} · ${live.viewerCount} spectateurs',
                    style: FunetTypography.labelSmall(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final TendanceEventCard event;

  @override
  Widget build(BuildContext context) {
    return FunetCard(
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              event.mediaUrl,
              width: 72,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: FunetTypography.labelLarge()),
                Text(
                  '${event.whenLabel} · ${event.placeLabel}',
                  style: FunetTypography.labelSmall(),
                ),
                Text(
                  '${event.creator} · ${event.interestedLabel}',
                  style: FunetTypography.labelSmall(
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _openCreator(BuildContext context, String username) {
  final needle = username.toLowerCase().replaceAll(' ', '');
  for (final u in [
    MockData.currentUser,
    ...MockData.chatUsers,
  ]) {
    if (u.username == needle ||
        u.displayName.toLowerCase().replaceAll(' ', '') == needle ||
        u.displayName == username) {
      UserProfilePage.open(context, u);
      return;
    }
  }
  UserProfilePage.open(
    context,
    UserProfile(
      id: 'discover_$needle',
      displayName: username,
      username: needle,
      bio: 'Créateur découvert sur FUNET.',
      profilePicture: 'https://picsum.photos/seed/discover-$needle/200',
      coverImage: 'https://picsum.photos/seed/discover-cover-$needle/900/500',
      followersCount: 1200,
      likesCount: 8400,
      country: '',
      city: '',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: const [],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2025, 1, 1),
    ),
  );
}
