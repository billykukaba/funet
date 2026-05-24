import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class ExploreFullscreen {
  const ExploreFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const _ExploreFullscreenPage());
  }
}

class _ExploreFullscreenPage extends StatefulWidget {
  const _ExploreFullscreenPage();

  @override
  State<_ExploreFullscreenPage> createState() => _ExploreFullscreenPageState();
}

class _ExploreFullscreenPageState extends State<_ExploreFullscreenPage> {
  ExploreCategory? _category;

  @override
  Widget build(BuildContext context) {
    if (_category == null) {
      return FunetFullscreenScaffold(
        title: 'Explore',
        subtitle: 'Que voulez-vous explorer ?',
        actions: [
          IconButton(
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.explore,
            ),
            icon: Icon(Icons.search, color: FunetColors.cyan.withOpacity(0.95)),
          ),
        ],
        body: ListView(
          children: [
            for (final category in ExploreCategory.values)
              FunetCategoryTile(
                icon: _iconFor(category),
                label: HomeMockData.exploreLabel(category),
                onTap: () => setState(() => _category = category),
              ),
          ],
        ),
      );
    }

    final items = HomeMockData.exploreItems(_category!);
    return FunetFullscreenScaffold(
      title: HomeMockData.exploreLabel(_category!),
      subtitle: 'Grille immersive · 3 publications par rangée',
      onBack: () => setState(() => _category = null),
      actions: [
        IconButton(
          onPressed: () => FunetInteractions.openSearch(
            context,
            scope: FunetSearchScope.explore,
          ),
          icon: Icon(Icons.search, color: FunetColors.cyan.withOpacity(0.95)),
        ),
      ],
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 3 / 5,
        ),
        itemCount: items.length,
        itemBuilder: (_, i) => _ExploreCard(item: items[i]),
      ),
    );
  }

  IconData _iconFor(ExploreCategory category) {
    switch (category) {
      case ExploreCategory.trendingPosts:
        return Icons.photo_outlined;
      case ExploreCategory.trendingVideos:
        return Icons.play_circle_outline;
      case ExploreCategory.trendingCreators:
        return Icons.person_outline;
      case ExploreCategory.trendingFuText:
        return Icons.text_fields_rounded;
      case ExploreCategory.discovert:
        return Icons.event_outlined;
      case ExploreCategory.lives:
        return Icons.sensors;
      case ExploreCategory.events:
        return Icons.celebration_outlined;
    }
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.item});

  final ExploreGridItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          ProfileNavigation.openUsername(context, item.authorUsername),
      child: ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(item.imageUrl, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.75),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: FunetColors.cyan.withOpacity(0.95),
                  ),
                ),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
