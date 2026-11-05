import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/features/store/presentation/discovert_favorites_page.dart';

class FunetSettingsHubPage extends StatefulWidget {
  const FunetSettingsHubPage({super.key, required this.config});

  final FunetSettingsHubConfig config;

  static void open(BuildContext context, FunetSettingsHubConfig config) {
    openFunetFullscreen(context, FunetSettingsHubPage(config: config));
  }

  @override
  State<FunetSettingsHubPage> createState() => _FunetSettingsHubPageState();
}

class _FunetSettingsHubPageState extends State<FunetSettingsHubPage> {
  final _searchController = TextEditingController();
  var _searching = false;
  var _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        _query = '';
      }
    });
  }

  void _onItemTap(BuildContext context, FunetSettingItem item) {
    if (item.onTap != null) {
      item.onTap!(context);
      return;
    }
    if (item.label == 'Discovert favoris') {
      DiscovertFavoritesPage.open(context);
      return;
    }
    FunetSettingDetailPage.open(
      context,
      title: item.label,
      description: item.description,
      options: item.options,
      icon: item.icon,
      iconColor: FunetSettingsColors.forSetting(
        icon: item.icon,
        label: item.label,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    return FunetSettingsScaffold(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FunetSettingsHeader(
            title: config.featureTitle,
            subtitle: config.badge == null
                ? config.featureSubtitle
                : '${config.featureSubtitle} · ${config.badge}',
            onBack: () => FunetBackNavigation.pop(context),
            onSearch: _toggleSearch,
          ),
          if (_searching)
            FunetSettingsSearchField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
            ),
        ],
      ),
      body: FunetSettingsSectionList(
        sections: config.sections,
        query: _query,
        onItemTap: _onItemTap,
      ),
    );
  }
}

/// Filtre local (libellé, description, options) — aucune logique métier.
List<FunetSettingSection> filterFunetSettingSections(
  List<FunetSettingSection> sections,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return sections;
  bool matches(FunetSettingItem item) =>
      item.label.toLowerCase().contains(q) ||
      item.description.toLowerCase().contains(q) ||
      item.options.any((o) => o.label.toLowerCase().contains(q));
  return [
    for (final section in sections)
      if (section.items.any(matches))
        FunetSettingSection(
          title: section.title,
          items: section.items.where(matches).toList(),
        ),
  ];
}

/// Groupes de paramètres FUNET rendus avec le design system officiel.
///
/// Partagé par les hubs de fonctionnalité et la page principale.
class FunetSettingsSectionList extends StatelessWidget {
  const FunetSettingsSectionList({
    super.key,
    required this.sections,
    required this.onItemTap,
    this.query = '',
    this.showDividers = true,
  });

  final List<FunetSettingSection> sections;
  final void Function(BuildContext context, FunetSettingItem item) onItemTap;
  final String query;

  /// Désactiver pour une carte dense type Telegram (page Paramètres principale).
  final bool showDividers;

  static bool _isDangerItem(String label) {
    final l = label.toLowerCase();
    return l.contains('déconnect') ||
        l.contains('deconnect') ||
        l.contains('supprimer le compte');
  }

  @override
  Widget build(BuildContext context) {
    final visible = filterFunetSettingSections(sections, query);
    if (visible.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 32, 20, 32),
        child: Text(
          'Aucun paramètre trouvé',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: FunetSettingsColors.subtitle,
            fontSize: 14,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < visible.length; i++)
          FunetSettingsAppear(
            index: i,
            child: FunetSettingsSection(
              title: visible[i].title.isEmpty
                  ? null
                  : visible[i].title.toUpperCase(),
              showDividers: showDividers,
              children: [
                for (final item in visible[i].items)
                  _isDangerItem(item.label)
                      ? FunetSettingsDangerTile(
                          icon: item.icon,
                          title: item.label,
                          subtitle: item.description,
                          onTap: () => onItemTap(context, item),
                        )
                      : FunetSettingsTile(
                          icon: item.icon,
                          iconColor: FunetSettingsColors.forSetting(
                            icon: item.icon,
                            label: item.label,
                          ),
                          title: item.label,
                          subtitle: item.description,
                          onTap: () => onItemTap(context, item),
                        ),
              ],
            ),
          ),
      ],
    );
  }
}
