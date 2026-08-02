import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

/// Explore — accueil principal de Home (découverte mondiale).
class ExploreFullscreen {
  const ExploreFullscreen._();

  static void open(BuildContext context) {
    openFunetFullscreen(context, const _ExploreFullscreenPage());
  }
}

enum _ExploreRegion {
  world,
  africa,
  europe,
  americas,
  asia,
  oceania,
}

class _ExploreFullscreenPage extends StatefulWidget {
  const _ExploreFullscreenPage();

  @override
  State<_ExploreFullscreenPage> createState() => _ExploreFullscreenPageState();
}

class _ExploreFullscreenPageState extends State<_ExploreFullscreenPage> {
  _ExploreRegion? _region;

  static const _creators = [
    ('Aiko Vibe', 'Tokyo'),
    ('Luca Motion', 'Milan'),
    ('NovaPulse', 'Freetown'),
    ('SkyRift', 'Montréal'),
    ('OceanRae', 'Accra'),
    ('Mila Craft', 'Paris'),
  ];

  static const _topics = [
    'Créateurs émergents',
    'Culture & art',
    'Tech & innovation',
    'Musique live',
    'Sport & fitness',
    'Communautés FUNET',
  ];

  @override
  Widget build(BuildContext context) {
    if (_region == null) {
      return FunetFullscreenScaffold(
        title: 'Explore',
        subtitle: 'Découvrir le monde FUNET',
        actions: [
          IconButton(
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.explore,
              hint: 'Explorer créateurs, sujets, régions…',
            ),
            icon: FunetIcon(
              FunetSymbols.search,
              color: FunetColors.cyan.withOpacity(0.95),
            ),
          ),
        ],
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _ExploreHeroBanner(
              onTap: () => setState(() => _region = _ExploreRegion.world),
            ),
            const SizedBox(height: 20),
            Text(
              'Régions',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: FunetColors.cyan.withOpacity(0.95),
              ),
            ),
            const SizedBox(height: 10),
            for (final region in _ExploreRegion.values)
              if (region != _ExploreRegion.world)
                FunetCategoryTile(
                  icon: FunetSymbols.publicGlobe,
                  label: _regionLabel(region),
                  onTap: () => setState(() => _region = region),
                ),
            const SizedBox(height: 20),
            Text(
              'Sujets du moment',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: FunetColors.cyan.withOpacity(0.95),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final topic in _topics)
                  ActionChip(
                    label: Text(topic),
                    onPressed: () => FunetInteractions.openSearch(
                      context,
                      scope: FunetSearchScope.explore,
                      hint: topic,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    final label = _regionLabel(_region!);
    return FunetFullscreenScaffold(
      title: label,
      subtitle: 'Explore · créateurs et contenus',
      onBack: () => setState(() => _region = null),
      actions: [
        IconButton(
          onPressed: () => FunetInteractions.openSearch(
            context,
            scope: FunetSearchScope.explore,
            hint: 'Rechercher dans $label…',
          ),
          icon: FunetIcon(
            FunetSymbols.search,
            color: FunetColors.cyan.withOpacity(0.95),
          ),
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
        itemCount: _creators.length,
        itemBuilder: (_, i) {
          final (name, city) = _creators[i];
          return _ExploreDiscoveryCard(
            title: name,
            subtitle: city,
            imageUrl:
                'https://picsum.photos/seed/explore-$name-$label/600/1000',
            onTap: () => ProfileNavigation.openUsername(context, name),
          );
        },
      ),
    );
  }

  static String _regionLabel(_ExploreRegion region) {
    switch (region) {
      case _ExploreRegion.world:
        return 'Monde entier';
      case _ExploreRegion.africa:
        return 'Afrique';
      case _ExploreRegion.europe:
        return 'Europe';
      case _ExploreRegion.americas:
        return 'Amériques';
      case _ExploreRegion.asia:
        return 'Asie';
      case _ExploreRegion.oceania:
        return 'Océanie';
    }
  }
}

class _ExploreHeroBanner extends StatelessWidget {
  const _ExploreHeroBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Image.network(
              'https://picsum.photos/seed/explore-world/900/400',
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withOpacity(0.75),
                    Colors.black.withOpacity(0.25),
                  ],
                ),
              ),
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Row(
                        children: [
                          FunetIcon(
                            FunetSymbols.publicGlobe,
                            color: FunetColors.cyan,
                            size: 28,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Explorer le monde',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Créateurs, cultures et communautés FUNET partout sur la planète.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreDiscoveryCard extends StatelessWidget {
  const _ExploreDiscoveryCard({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(imageUrl, fit: BoxFit.cover),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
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
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: FunetColors.cyan.withOpacity(0.95),
                    ),
                  ),
                  Text(
                    title,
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
