import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';

/// Bloc de recommandation intercalé dans le fil Home (style Découvrir).
class HomeFeedRecommendationBlock extends StatelessWidget {
  const HomeFeedRecommendationBlock({
    super.key,
    required this.kind,
  });

  final HomeFeedRecoKind kind;

  @override
  Widget build(BuildContext context) {
    return _RecoAppear(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FunetSectionHeader(
              title: kind.title,
              padding: const EdgeInsets.only(bottom: 10),
            ),
            switch (kind) {
              HomeFeedRecoKind.creators => const _CreatorsRail(),
              HomeFeedRecoKind.lives => const _LivesRail(),
              HomeFeedRecoKind.fusions => const _FusionsRail(),
              HomeFeedRecoKind.events => const _EventsRail(),
              HomeFeedRecoKind.premium => const _PremiumRail(),
              HomeFeedRecoKind.peopleYouMayKnow => const _PeopleRail(),
            },
          ],
        ),
      ),
    );
  }
}

class _RecoAppear extends StatefulWidget {
  const _RecoAppear({required this.child});

  final Widget child;

  @override
  State<_RecoAppear> createState() => _RecoAppearState();
}

class _RecoAppearState extends State<_RecoAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: FunetMotion.appear);
    _opacity = CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (FunetMotion.reduce(context)) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class _CreatorsRail extends StatelessWidget {
  const _CreatorsRail();

  @override
  Widget build(BuildContext context) {
    final creators = [
      ...AbonnerMockData.discover,
      ...AbonnerMockData.trending,
    ];
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: creators.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _CreatorCard(user: creators[i]),
      ),
    );
  }
}

class _PeopleRail extends StatelessWidget {
  const _PeopleRail();

  @override
  Widget build(BuildContext context) {
    final people = [
      ...AbonnerMockData.suggested,
      ...AbonnerMockData.mutual,
    ];
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: people.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => _CreatorCard(user: people[i]),
      ),
    );
  }
}

class _PremiumRail extends StatelessWidget {
  const _PremiumRail();

  @override
  Widget build(BuildContext context) {
    final premium = [
      MockData.currentUser,
      ...MockData.chatUsers,
    ].where((u) => u.subscriptionType == SubscriptionType.premium).toList();
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: premium.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final u = premium[i];
          return _ProfileMiniCard(
            name: u.displayName,
            subtitle: u.country.isEmpty ? 'Premium' : u.country,
            avatarUrl: u.profilePicture,
            premium: true,
            onTap: () => UserProfilePage.open(context, u),
          );
        },
      ),
    );
  }
}

class _LivesRail extends StatelessWidget {
  const _LivesRail();

  @override
  Widget build(BuildContext context) {
    final lives = LiveMockData.liveStreams.take(5).toList();
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: lives.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final live = lives[i];
          return SizedBox(
            width: 168,
            child: FunetCard(
              pressable: true,
              padding: EdgeInsets.zero,
              onTap: () => LiveViewPage.open(context, live),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(live.mediaUrl, fit: BoxFit.cover),
                          Positioned(
                            left: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: FunetColorRoles.liveState,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                    child: Text(
                      live.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelMedium(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EventsRail extends StatelessWidget {
  const _EventsRail();

  @override
  Widget build(BuildContext context) {
    const events = TendanceMockData.events;
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final e = events[i];
          return SizedBox(
            width: 200,
            child: FunetCard(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      e.mediaUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          e.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FunetTypography.labelMedium(),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${e.whenLabel} · ${e.placeLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FunetTypography.labelSmall(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FusionsRail extends StatelessWidget {
  const _FusionsRail();

  static const _items = [
    ('Fusion design critique', '4 participants · Ouverte', 'FUS-4821'),
    ('Session créateurs FR', '6 participants · Ouverte', 'FUS-9910'),
    ('Late night vocal', '2 participants · Ouverte', 'FUS-2204'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final item = _items[i];
          return SizedBox(
            width: 188,
            child: FunetCard(
              pressable: true,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              onTap: () => FusionSetupPage.open(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FunetIcon(
                    FunetSymbols.groups,
                    size: 22,
                    color: FunetColorRoles.iconSecondary,
                  ),
                  const Spacer(),
                  Text(
                    item.$1,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: FunetTypography.labelMedium(),
                  ),
                  const SizedBox(height: 2),
                  Text(item.$2, style: FunetTypography.labelSmall()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Carte créateur — avatar, infos + bouton « S'abonner » individuel.
class _CreatorCard extends StatefulWidget {
  const _CreatorCard({required this.user});

  final SuggestedUser user;

  @override
  State<_CreatorCard> createState() => _CreatorCardState();
}

class _CreatorCardState extends State<_CreatorCard> {
  var _following = false;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return SizedBox(
      width: 108,
      child: FunetCard(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        child: Column(
          children: [
            FunetPressable(
              onTap: () => _openSuggested(context, user),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(user.avatarUrl),
                  ),
                  const SizedBox(height: 6),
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
            const SizedBox(height: 6),
            // Bouton propre à cette carte uniquement.
            SizedBox(
              width: double.infinity,
              child: FunetFollowButton(
                following: _following,
                compact: true,
                expanded: true,
                onPressed: () => setState(() => _following = !_following),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMiniCard extends StatelessWidget {
  const _ProfileMiniCard({
    required this.name,
    required this.subtitle,
    required this.avatarUrl,
    required this.onTap,
    this.premium = false,
  });

  final String name;
  final String subtitle;
  final String avatarUrl;
  final VoidCallback onTap;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: FunetCard(
        pressable: true,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        onTap: onTap,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundImage: NetworkImage(avatarUrl),
                ),
                if (premium)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A1F28),
                        shape: BoxShape.circle,
                      ),
                      child: const FunetIcon(
                        FunetSymbols.workspacePremium,
                        size: 12,
                        color: FunetColorRoles.premiumState,
                        filled: true,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FunetTypography.labelMedium(),
            ),
            Text(
              subtitle,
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

void _openSuggested(BuildContext context, SuggestedUser user) {
  final needle = user.username.toLowerCase().replaceAll(' ', '');
  for (final u in [
    MockData.currentUser,
    ...MockData.chatUsers,
  ]) {
    if (u.username == needle ||
        u.displayName.toLowerCase().replaceAll(' ', '') == needle ||
        u.displayName == user.username) {
      UserProfilePage.open(context, u);
      return;
    }
  }
  UserProfilePage.open(
    context,
    UserProfile(
      id: 'home_reco_$needle',
      displayName: user.username,
      username: needle,
      bio: 'Créateur recommandé sur FUNET.',
      profilePicture: user.avatarUrl,
      coverImage: 'https://picsum.photos/seed/home-reco-$needle/900/500',
      followersCount: 1200,
      likesCount: 8400,
      country: user.country,
      city: '',
      online: true,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: const [],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2025, 1, 1),
    ),
  );
}
