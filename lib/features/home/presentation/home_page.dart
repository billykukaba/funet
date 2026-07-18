import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/home/presentation/fullscreen/store_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/abonner_top_button.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_card.dart';
import 'package:funet/features/home/presentation/widgets/home_publish_zone.dart';
import 'package:funet/features/home/presentation/widgets/home_section_divider.dart';
import 'package:funet/features/home/presentation/widgets/home_sub_feature_bar.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/core/navigation/funet_scroll_nav_listener.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/jarvis/widgets/jarvis_siri_mic_button.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static var _loggedRender = false;
  HomeSubFeature _active = HomeSubFeature.explore;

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
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.home,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HomeTopBar(),
              const SizedBox(height: 8),
              HomeSubFeatureBar(
                active: _active,
                onChanged: (feature) => setState(() => _active = feature),
              ),
              const HomeSectionDivider(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey(_active),
                    child: switch (_active) {
                      HomeSubFeature.explore => const _ExploreFeed(),
                      HomeSubFeature.tendance => const HomeTendancePanel(),
                      HomeSubFeature.classement => const HomeClassementPanel(),
                      HomeSubFeature.alertes => const HomeAlertesPanel(),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: const JarvisSiriMicButton(
        heroTag: 'jarvis_siri_mic_home',
      ),
    );
  }
}

class _ExploreFeed extends StatelessWidget {
  const _ExploreFeed();

  @override
  Widget build(BuildContext context) {
    final horizontalPadding =
        MediaQuery.sizeOf(context).width >= 800 ? 16.0 : 8.0;

    return FunetScrollNavListener(
      enabled: true,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _StoriesStrip()),
          const SliverToBoxAdapter(child: HomeSectionDivider()),
          const SliverToBoxAdapter(child: HomePublishZone()),
          const SliverToBoxAdapter(child: HomeSectionDivider()),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              4,
              horizontalPadding,
              110,
            ),
            sliver: SliverList.builder(
              itemBuilder: (context, index) {
                final item = MockData.publications[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: HomePublicationCard(post: item),
                );
              },
              itemCount: MockData.publications.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        children: [
          const FunetHomeLogo(),
          const Spacer(),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => StoreFullscreen.open(context),
                icon: FunetIcon(
                  FunetSymbols.storefront,
                  color: FunetColors.cyan.withOpacity(0.95),
                ),
                tooltip: 'Home · Paramètres',
              ),
              const AbonnerTopButton(),
              IconButton(
                onPressed: () => FunetInteractions.openSearch(
                  context,
                  scope: FunetSearchScope.home,
                ),
                icon: FunetIcon(
                  FunetSymbols.search,
                  color: FunetColors.cyan.withOpacity(0.95),
                ),
                tooltip: 'Search',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoriesStrip extends StatelessWidget {
  const _StoriesStrip();

  @override
  Widget build(BuildContext context) {
    final stripHeight = MediaQuery.sizeOf(context).height < 700 ? 160.0 : 190.0;
    final maxWidth =
        HomeExploreLayout.maxFeedWidth(MediaQuery.sizeOf(context).width);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          height: stripHeight,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            scrollDirection: Axis.horizontal,
            itemCount: MockData.stories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (_, index) {
              final image = MockData.stories[index];
              return SizedBox(
                width: 118,
                child: GestureDetector(
                  onTap: () => StoryViewerPage.open(
                    context,
                    stories: StoryMockData.stories,
                    initialIndex: index,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(image, fit: BoxFit.cover),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withOpacity(0.7),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(radius: 11),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Creator ${index + 1}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
