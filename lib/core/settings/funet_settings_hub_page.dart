import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/store/presentation/discovert_favorites_page.dart';

class FunetSettingsHubPage extends StatelessWidget {
  const FunetSettingsHubPage({super.key, required this.config});

  final FunetSettingsHubConfig config;

  static void open(BuildContext context, FunetSettingsHubConfig config) {
    openFunetFullscreen(context, FunetSettingsHubPage(config: config));
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: config.featureTitle,
      subtitle: config.featureSubtitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _FeatureBanner(config: config),
          const SizedBox(height: 20),
          for (final section in config.sections) ...[
            Text(
              section.title.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: FunetColorRoles.secondaryText,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < section.items.length; i++) ...[
                    _SettingTile(item: section.items[i]),
                    if (i < section.items.length - 1)
                      Divider(
                        height: 1,
                        indent: 56,
                        color: Colors.white.withOpacity(0.06),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

class _FeatureBanner extends StatelessWidget {
  const _FeatureBanner({required this.config});

  final FunetSettingsHubConfig config;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FunetColorRoles.neutralSurfaceStrong,
            FunetColorRoles.neutralSurface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FunetColorRoles.neutralBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: FunetColorRoles.neutralSurfaceStrong,
            ),
            child: Icon(config.featureIcon, color: FunetColorRoles.neutralIcon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.featureTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  config.featureSubtitle,
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
                if (config.badge != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    config.badge!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.item});

  final FunetSettingItem item;

  @override
  Widget build(BuildContext context) {
    final iconColor = FunetSemanticIconColors.forSetting(
      icon: item.icon,
      label: item.label,
    );
    return ListTile(
      leading: FunetIcon(item.icon, color: iconColor, size: 22),
      title: Text(item.label),
      subtitle: Text(
        item.description,
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withOpacity(0.5),
        ),
      ),
      trailing: Icon(
        FunetSymbols.chevronRight,
        color: Colors.white.withOpacity(0.35),
      ),
      onTap: () {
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
        );
      },
    );
  }
}
