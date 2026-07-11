import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/models/publication_reactions.dart';
import 'package:funet/core/widgets/funet_post.dart';
import 'package:funet/core/widgets/publications/discovert_content.dart';
import 'package:funet/core/widgets/publications/futext_content.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/home/presentation/fullscreen/store_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/abonner_top_button.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_sub_feature_bar.dart';
import 'package:funet/features/publish/presentation/publish_hub_page.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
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
          child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: _HomeTopBar()),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            const SliverToBoxAdapter(child: HomeSubFeatureBar()),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(child: _StoriesStrip()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 110),
              sliver: SliverList.builder(
                itemBuilder: (context, index) {
                  final item = MockData.publications[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _PublicationCard(post: item),
                  );
                },
                itemCount: MockData.publications.length,
              ),
            ),
          ],
        ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const JarvisSiriMicButton(heroTag: 'jarvis_siri_mic_home'),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'publish',
            onPressed: () => PublishHubPage.open(context),
            child: const Icon(Icons.add),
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
                icon: Icon(
                  Icons.storefront_outlined,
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
                icon: Icon(
                  Icons.search,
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

    return SizedBox(
      height: stripHeight,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                            Colors.transparent
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(radius: 11),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text('Creator ${index + 1}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis)),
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
    );
  }
}

class _PublicationCard extends StatelessWidget {
  const _PublicationCard({required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    return FunetPost(
      isLongVideo: post.isLongVideo,
      minHeight: _minHeight,
      reactions: PublicationReactions.forPublication(context, post),
      content: _PublicationBody(post: post),
    );
  }

  double get _minHeight {
    if (post.isLongVideo) return 280;
    if (post.isFuText) return 200;
    if (post.isDiscovert) return 260;
    return 220;
  }
}

class _PublicationBody extends StatelessWidget {
  const _PublicationBody({required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AuthorRow(post: post),
        const SizedBox(height: 10),
        if (post.isFuText)
          FuTextContent(
            text: post.caption,
            aesthetic: post.fuTextAesthetic ?? FuTextAesthetic.softGradient,
          )
        else if (post.isDiscovert)
          DiscovertContent(
            title: post.discovertTitle ?? 'Upcoming Event',
            caption: post.caption,
            mediaUrl: post.mediaUrl,
            eventTime: post.eventTime,
          )
        else ...[
          Text(post.caption),
          const SizedBox(height: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                post.mediaUrl,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          '${post.views} views',
          style: TextStyle(color: Colors.white.withOpacity(0.65)),
        ),
      ],
    );
  }
}

class _AuthorRow extends StatelessWidget {
  const _AuthorRow({required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ProfileNavigation.openPublication(context, post),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(post.authorAvatar),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  post.authorName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (post.isFuText)
                FuTextTypeBadge(
                  aesthetic:
                      post.fuTextAesthetic ?? FuTextAesthetic.softGradient,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
