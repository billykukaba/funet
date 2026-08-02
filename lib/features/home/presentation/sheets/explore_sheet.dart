import 'package:flutter/material.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

class ExploreSheet {
  const ExploreSheet._();

  static void open(BuildContext context) {
    showFunetSheet(
      context,
      child: const _ExplorePicker(),
    );
  }
}

class _ExplorePicker extends StatelessWidget {
  const _ExplorePicker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const FunetSheetHeader(
          title: 'Explore',
          subtitle: 'Que voulez-vous explorer ?',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final cat in ExploreCategory.values)
                FunetSheetTile(
                  icon: _iconFor(cat),
                  label: HomeMockData.exploreLabel(cat),
                  onTap: () {
                    final host = context;
                    Navigator.pop(host);
                    _openExploreDetail(host, cat);
                  },
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  static IconData _iconFor(ExploreCategory cat) {
    switch (cat) {
      case ExploreCategory.trendingPosts:
        return FunetSymbols.gridView;
      case ExploreCategory.trendingVideos:
        return FunetSymbols.playCircle;
      case ExploreCategory.trendingCreators:
        return FunetSymbols.person;
      case ExploreCategory.trendingFuText:
        return FunetSymbols.autoAwesome;
      case ExploreCategory.discovert:
        return FunetSymbols.event;
      case ExploreCategory.lives:
        return FunetSymbols.sensors;
      case ExploreCategory.events:
        return FunetSymbols.celebration;
    }
  }

  static void _openExploreDetail(BuildContext context, ExploreCategory cat) {
    showFunetSheet(
      context,
      child: _ExploreDetail(category: cat),
    );
  }
}

class _ExploreDetail extends StatelessWidget {
  const _ExploreDetail({required this.category});

  final ExploreCategory category;

  @override
  Widget build(BuildContext context) {
    final title = HomeMockData.exploreLabel(category);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetSheetHeader(title: title, subtitle: 'Tendances FUNET'),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: 6,
            itemBuilder: (_, i) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: FunetColorRoles.neutralSurfaceStrong,
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(color: FunetColorRoles.secondaryText),
                  ),
                ),
                title: Text('$title #${i + 1}'),
                subtitle: Text(
                  'Contenu viral · ${(i + 1) * 12}K vues',
                  style: TextStyle(color: Colors.white.withOpacity(0.55)),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
