import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/live/funet_live_session_store.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_online_presence_card.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/store_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/abonner_top_button.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_arrival_controller.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_recommendation_block.dart';
import 'package:funet/features/home/presentation/widgets/home_floating_chrome_controller.dart';
import 'package:funet/features/home/presentation/widgets/funet_jarvis_digest_card.dart';
import 'package:funet/features/home/presentation/widgets/home_incoming_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_new_posts_chip.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_card.dart';
import 'package:funet/features/home/presentation/widgets/home_publish_zone.dart';
import 'package:funet/features/home/presentation/widgets/home_section_divider.dart';
import 'package:funet/core/vision/funet_jarvis_digest.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/core/navigation/funet_scroll_nav_listener.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/core/video/funet_active_video_controller.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static var _loggedRender = false;

  final _chrome = HomeFloatingChromeController();
  final _chromeKey = GlobalKey();

  /// Hauteur mesurée de la couche flottante.
  /// Padding feed au repos : le padding défile ensuite hors écran → pas de trou.
  double _chromeHeight = 72;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_loggedRender) {
        _loggedRender = true;
        VoicePipelineLog.homeReady();
      }
      _measureChrome();
    });
  }

  @override
  void dispose() {
    _chrome.dispose();
    super.dispose();
  }

  void _measureChrome() {
    final box = _chromeKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final h = box.size.height;
    if ((h - _chromeHeight).abs() < 0.5) return;
    setState(() => _chromeHeight = h);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureChrome());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.home,
        // bottom: false — le fil passe sous la nav transparente (style X).
        child: SafeArea(
          bottom: false,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: _HomeFeed(
                  chrome: _chrome,
                  topInset: _chromeHeight,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ListenableBuilder(
                  listenable: _chrome,
                  builder: (context, _) {
                    final reduce = FunetMotion.reduce(context);
                    final opacity = reduce
                        ? (_chrome.opacity > 0.5 ? 1.0 : 0.0)
                        : _chrome.opacity;
                    return IgnorePointer(
                      ignoring: !_chrome.absorbsPointers,
                      child: Opacity(
                        opacity: opacity,
                        child: KeyedSubtree(
                          key: _chromeKey,
                          child: const _HomeFloatingChrome(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Logo + actions Home — voile léger qui fade avec la couche (contenu visible derrière).
class _HomeFloatingChrome extends StatelessWidget {
  const _HomeFloatingChrome();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            FunetColors.background.withOpacity(0.55),
            FunetColors.background.withOpacity(0.18),
            FunetColors.background.withOpacity(0),
          ],
          stops: const [0.0, 0.72, 1.0],
        ),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HomeTopBar(),
          _HomeHeaderDivider(),
        ],
      ),
    );
  }
}

/// Fil Home — catalogue figé pendant le scroll ; chip pour révéler le nouveau contenu.
class _HomeFeed extends StatefulWidget {
  const _HomeFeed({
    required this.chrome,
    required this.topInset,
  });

  final HomeFloatingChromeController chrome;
  final double topInset;

  @override
  State<_HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<_HomeFeed> {
  final _arrival = HomeFeedArrivalController();
  final _scroll = ScrollController();
  final _postsAnchorKey = GlobalKey();

  Timer? _demoTimer;
  var _demoCursor = 0;

  static List<Publication> _catalogSnapshot() => [
        ...FunetLiveSessionStore.instance.publishedFromLive,
        ...MockData.publications,
      ];

  @override
  void initState() {
    super.initState();
    _arrival.bootstrap(_catalogSnapshot());
    FunetLiveSessionStore.instance.addListener(_onLiveCatalog);
    _scroll.addListener(_onScrollOffset);
    // Démo Module 5 : nouvelles pubs en arrière-plan (sans saut de feed).
    _demoTimer = Timer.periodic(const Duration(seconds: 14), (_) {
      if (!mounted) return;
      final pool = HomeIncomingMockData.pool;
      if (_demoCursor >= pool.length) return;
      final next = pool[_demoCursor++];
      _arrival.offerIncoming([next]);
    });
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    FunetLiveSessionStore.instance.removeListener(_onLiveCatalog);
    _scroll.removeListener(_onScrollOffset);
    _scroll.dispose();
    _arrival.dispose();
    super.dispose();
  }

  void _onLiveCatalog() {
    _arrival.syncCatalog(_catalogSnapshot());
  }

  void _onScrollOffset() {
    if (!_scroll.hasClients) return;
    _arrival.reportScrollPixels(_scroll.offset);
  }

  void _revealNewPosts() {
    final revealed = _arrival.revealPending();
    if (revealed.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor = _postsAnchorKey.currentContext;
      final reduce = FunetMotion.reduce(context);
      final duration = reduce ? Duration.zero : FunetMotion.medium;
      if (anchor != null) {
        Scrollable.ensureVisible(
          anchor,
          alignment: 0.02,
          duration: duration,
          curve: FunetMotion.enterCurve,
        );
      } else if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: duration,
          curve: FunetMotion.enterCurve,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding =
        MediaQuery.sizeOf(context).width >= 800 ? 16.0 : 8.0;

    return FunetScrollNavListener(
      enabled: true,
      child: ListenableBuilder(
        listenable: _arrival,
        builder: (context, _) {
          final feed = HomeFeedComposer.compose(_arrival.committed);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  widget.chrome.handleScrollNotification(n);
                  if (n is ScrollUpdateNotification ||
                      n is ScrollEndNotification) {
                    FunetActiveVideoController.instance.requestVisibilityScan();
                    if (n.metrics.axis == Axis.vertical) {
                      _arrival.reportScrollPixels(n.metrics.pixels);
                    }
                  }
                  return false;
                },
                child: CustomScrollView(
                  key: const PageStorageKey<String>('home-feed-scroll'),
                  controller: _scroll,
                  slivers: [
                    SliverToBoxAdapter(child: SizedBox(height: widget.topInset)),
                    const SliverToBoxAdapter(child: _StatutsSection()),
                    const SliverToBoxAdapter(child: HomeSectionDivider()),
                    const SliverToBoxAdapter(child: HomePublishZone()),
                    const SliverToBoxAdapter(child: HomeSectionDivider()),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: FunetJarvisDigestCard(
                          provider: CoreSocialDigestProvider(),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      key: _postsAnchorKey,
                      child: const SizedBox(height: 4),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        110,
                      ),
                      sliver: SliverList.builder(
                        itemBuilder: (context, index) {
                          final entry = feed[index];
                          return switch (entry) {
                            HomeFeedPostEntry(:final post, :final keyId) =>
                              Padding(
                                key: ValueKey(keyId),
                                padding: const EdgeInsets.only(bottom: 24),
                                child: _NewPublicationAppear(
                                  animate: _arrival.wasJustRevealed(post.id),
                                  onSettled: () =>
                                      _arrival.clearJustRevealed(post.id),
                                  child: HomePublicationCard(post: post),
                                ),
                              ),
                            HomeFeedRecoEntry(:final kind, :final slot) =>
                              Padding(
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
              ),
              Positioned(
                top: widget.topInset + 6,
                left: 16,
                right: 16,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: HomeNewPostsChip(
                    count: _arrival.pendingCount,
                    onTap: _revealNewPosts,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Apparition légère des publications nouvellement révélées.
class _NewPublicationAppear extends StatefulWidget {
  const _NewPublicationAppear({
    required this.animate,
    required this.child,
    this.onSettled,
  });

  final bool animate;
  final Widget child;
  final VoidCallback? onSettled;

  @override
  State<_NewPublicationAppear> createState() => _NewPublicationAppearState();
}

class _NewPublicationAppearState extends State<_NewPublicationAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: FunetMotion.medium);
    _opacity = CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: FunetMotion.enterCurve));
    if (widget.animate) {
      _c.forward().whenComplete(() => widget.onSettled?.call());
    } else {
      _c.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant _NewPublicationAppear oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !oldWidget.animate) {
      _c.forward(from: 0).whenComplete(() => widget.onSettled?.call());
    }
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
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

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
