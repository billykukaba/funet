import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_online_presence_card.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/store_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/abonner_top_button.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_recommendation_block.dart';
import 'package:funet/features/home/presentation/widgets/funet_jarvis_digest_card.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_card.dart';
import 'package:funet/features/home/presentation/widgets/home_publish_zone.dart';
import 'package:funet/features/home/presentation/widgets/home_section_divider.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/core/navigation/funet_scroll_nav_listener.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/core/jarvis/widgets/jarvis_siri_mic_button.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static var _loggedRender = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_loggedRender) return;
      _loggedRender = true;
      VoicePipelineLog.homeReady();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.home,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HomeTopBar(),
              _HomeHeaderDivider(),
              Expanded(child: _HomeFeed()),
            ],
          ),
        ),
      ),
      floatingActionButton: JarvisSiriMicButton(
        heroTag: 'jarvis_siri_mic_home',
      ),
    );
  }
}

class _HomeFeed extends StatelessWidget {
  const _HomeFeed();

  @override
  Widget build(BuildContext context) {
    final horizontalPadding =
        MediaQuery.sizeOf(context).width >= 800 ? 16.0 : 8.0;
    final feed = HomeFeedComposer.compose(MockData.publications);

    return FunetScrollNavListener(
      enabled: true,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _StatutsSection()),
          const SliverToBoxAdapter(child: HomeSectionDivider()),
          const SliverToBoxAdapter(child: HomePublishZone()),
          const SliverToBoxAdapter(child: HomeSectionDivider()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: FunetJarvisDigestCard(),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              4,
              horizontalPadding,
              110,
            ),
            sliver: SliverList.builder(
              itemBuilder: (context, index) {
                final entry = feed[index];
                return switch (entry) {
                  HomeFeedPostEntry(:final post, :final keyId) => Padding(
                      key: ValueKey(keyId),
                      padding: const EdgeInsets.only(bottom: 24),
                      child: HomePublicationCard(post: post),
                    ),
                  HomeFeedRecoEntry(:final kind, :final slot) => Padding(
                      key: ValueKey('home-reco-$slot-${kind.name}'),
                      padding: const EdgeInsets.only(bottom: 20),
                      child: HomeFeedRecommendationBlock(kind: kind),
                    ),
                };
              },
              itemCount: feed.length,
            ),
          ),
        ],
      ),
    );
  }
}

/// En-tête Home : FUNET | S’abonner · Recherche | Alertes · Store
class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 400;
    final density =
        compact ? VisualDensity.compact : VisualDensity.standard;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 16,
        10,
        compact ? 8 : 12,
        8,
      ),
      child: Row(
        children: [
          const Flexible(
            flex: 0,
            child: FunetHomeLogo(),
          ),
          SizedBox(width: compact ? 8 : 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Flexible(child: AbonnerTopButton()),
                IconButton(
                  visualDensity: density,
                  constraints: compact
                      ? const BoxConstraints(minWidth: 40, minHeight: 40)
                      : null,
                  onPressed: () => FunetInteractions.openSearch(
                    context,
                    scope: FunetSearchScope.home,
                  ),
                  icon: FunetIcon(
                    FunetSymbols.search,
                    color: FunetColorRoles.neutralIcon,
                    size: compact ? 22 : null,
                  ),
                  tooltip: 'Search',
                ),
              ],
            ),
          ),
          _AlertesHeaderButton(compact: compact, density: density),
          IconButton(
            visualDensity: density,
            constraints: compact
                ? const BoxConstraints(minWidth: 40, minHeight: 40)
                : null,
            onPressed: () => StoreFullscreen.open(context),
            icon: FunetIcon(
              FunetSymbols.storefront,
              color: FunetColorRoles.neutralIcon,
              size: compact ? 22 : null,
            ),
            tooltip: 'Store',
          ),
        ],
      ),
    );
  }
}

class _AlertesHeaderButton extends StatelessWidget {
  const _AlertesHeaderButton({
    required this.compact,
    required this.density,
  });

  final bool compact;
  final VisualDensity density;

  @override
  Widget build(BuildContext context) {
    final count = HomeMockData.notifications.length;

    return IconButton(
      visualDensity: density,
      constraints: compact
          ? const BoxConstraints(minWidth: 40, minHeight: 40)
          : null,
      onPressed: () => AlertesFullscreen.open(context),
      tooltip: 'Alertes',
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: FunetColorRoles.activeIndicator,
        label: count > 9
            ? const Text('9+', style: TextStyle(fontSize: 9, color: Colors.white))
            : Text(
                '$count',
                style: const TextStyle(fontSize: 9, height: 1.1, color: Colors.white),
              ),
        child: FunetIcon(
          FunetSymbols.notifications,
          color: FunetColorRoles.neutralIcon,
          size: compact ? 22 : null,
        ),
      ),
    );
  }
}

/// Ligne de séparation clairement visible sous l’en-tête Home.
class _HomeHeaderDivider extends StatelessWidget {
  const _HomeHeaderDivider();

  @override
  Widget build(BuildContext context) {
    return const FunetHairline(
      padding: EdgeInsets.fromLTRB(16, 2, 16, 6),
      height: 1.25,
    );
  }
}

class _StatutsSection extends StatelessWidget {
  const _StatutsSection();

  @override
  Widget build(BuildContext context) {
    final maxWidth =
        HomeExploreLayout.maxFeedWidth(MediaQuery.sizeOf(context).width);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FunetSectionHeader(title: 'Statuts'),
            _StatusStrip(),
          ],
        ),
      ),
    );
  }
}

/// Statuts Home — mêmes cartes présence premium qu’utilisait Chat.
class _StatusStrip extends StatelessWidget {
  const _StatusStrip();

  List<UserProfile> get _statusUsers {
    final fromChat = ChatMockData.conversations.map((c) => c.user).toList();
    // Mélange volontaire online / offline pour démontrer l’anneau.
    return [
      MockData.currentUser,
      ...fromChat,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 400;
    final wide = width >= 900;
    final cardW = compact ? 100.0 : (wide ? 120.0 : 110.0);
    final cardH = cardW / FunetOnlinePresenceCard.aspectRatio;
    final avatarHalf = (cardW * 0.48).clamp(44.0, 60.0) / 2;
    final stripH = cardH + avatarHalf + 6 + (compact ? 16.0 : 18.0) + 4;
    final users = _statusUsers;

    return SizedBox(
      height: stripH,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(compact ? 8 : 4, 2, compact ? 20 : 8, 0),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (_, __) => SizedBox(width: compact ? 12 : 14),
        itemBuilder: (context, index) {
          final user = users[index];
          final delay = Duration(milliseconds: 36 * index);
          return _StatusAppear(
            delay: delay,
            child: FunetOnlinePresenceCard(
              key: ValueKey('status-${user.id}'),
              name: user.displayName,
              profileUrl: user.profilePicture,
              coverUrl: user.hasDistinctCover ? user.coverImage : null,
              isOnline: user.online,
              width: cardW,
              semanticHint: 'Ouvrir le statut',
              onTap: () => StoryViewerPage.open(
                context,
                stories: StoryMockData.stories,
                initialIndex: index % StoryMockData.stories.length,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusAppear extends StatefulWidget {
  const _StatusAppear({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  State<_StatusAppear> createState() => _StatusAppearState();
}

class _StatusAppearState extends State<_StatusAppear>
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
      begin: const Offset(0.04, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve));
    Future<void>.delayed(widget.delay, () {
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
