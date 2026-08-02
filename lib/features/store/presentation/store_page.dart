import 'package:flutter/material.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/features/store/presentation/discovert_favorites_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';
import 'package:funet/features/store/presentation/funet_trust_center_page.dart';

class StorePage extends StatelessWidget {
  const StorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        title: const Text('FUNET Store'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _StoreBanner(),
          const SizedBox(height: 20),
          for (final section in storeSettingsSections) ...[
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
              ),
              child: Column(
                children: [
                  for (var i = 0; i < section.items.length; i++) ...[
                    _StoreTile(item: section.items[i]),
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

class _StoreBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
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
            child: const FunetIcon(FunetSymbols.storefront,
                color: FunetColorRoles.neutralIcon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FUNET OS',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Centre de contrôle premium',
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.item});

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
        if (item.label.contains('confiance') ||
            item.label.contains('Confiance') ||
            item.label.contains('intégrité') ||
            item.label.contains('Intégrité')) {
          FunetTrustCenterPage.open(context);
          return;
        }
        if (item.label.contains('paiement') ||
            item.label.contains('Paiement') ||
            item.label.contains('premium') ||
            item.label.contains('Premium') ||
            item.label.contains('Monétisation')) {
          FunetPaymentsHubPage.open(context);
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
