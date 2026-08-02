import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_section_chrome.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_hero_illustration.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';

/// Hub Fusion premium — créer, rejoindre, programmer, historique, invitations.
class FusionPage extends StatelessWidget {
  const FusionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = FunetBreakpoints.isPhone(context);
    final pad = FunetBreakpoints.pageHorizontalPadding(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: Text('Fusion', style: FunetTypography.titleMedium()),
        toolbarHeight: 52,
        actions: [
          IconButton(
            onPressed: () => openFusionSettings(context),
            icon: const FunetIcon(FunetSymbols.tune),
            tooltip: 'Paramètres Fusion',
          ),
          IconButton(
            onPressed: () => FunetInteractions.openSearch(
              context,
              scope: FunetSearchScope.fusion,
            ),
            icon: const FunetIcon(FunetSymbols.search),
          ),
        ],
      ),
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.fusion,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              FunetCard(
                child: Row(
                  children: [
                    FunetIcon(
                      FunetSymbols.fusion,
                      color: FunetColorRoles.activeIndicator,
                      filled: true,
                    ),
                    const SizedBox(width: FunetSpacing.m),
                    Expanded(
                      child: Text(
                        'Communication vocale & vidéo immersive — '
                        'sans groupes traditionnels.',
                        style: FunetTypography.bodySmall(),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: compact ? 12 : 16),
              SizedBox(
                height: compact ? 140 : 180,
                child: const FusionHeroIllustration(),
              ),
              const SizedBox(height: FunetSpacing.l),
              FunetButton(
                label: 'Créer une Fusion',
                icon: const FunetIcon(FunetSymbols.fusion, size: 20),
                onPressed: () => FusionSetupPage.open(context),
                expanded: true,
              ),
              const SizedBox(height: FunetSpacing.m),
              const FunetSectionHeader(
                title: 'Actions',
                padding: EdgeInsets.only(bottom: 8),
              ),
              _HubAction(
                icon: FunetSymbols.personAdd,
                title: 'Rejoindre',
                subtitle: 'Entrer avec un code Fusion',
                onTap: () => _showJoinSheet(context),
              ),
              _HubAction(
                icon: FunetSymbols.event,
                title: 'Programmer',
                subtitle: 'Planifier une Fusion à venir',
                onTap: () => _showScheduleSheet(context),
              ),
              _HubAction(
                icon: FunetSymbols.history,
                title: 'Historique',
                subtitle: 'Vos dernières sessions',
                onTap: () => _showHistorySheet(context),
              ),
              _HubAction(
                icon: FunetSymbols.mail,
                title: 'Invitations',
                subtitle: 'Demandes Fusion reçues',
                onTap: () => openFunetFullscreen(
                  context,
                  const FunetInvitationsPage(),
                ),
              ),
              const SizedBox(height: FunetSpacing.l),
              Text(
                'Limites · Mobile 7 participants · Desktop 15',
                textAlign: TextAlign.center,
                style: FunetTypography.labelSmall(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  static Future<void> _showJoinSheet(BuildContext context) async {
    final controller = TextEditingController();
    String? code;
    try {
      code = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: FunetColorRoles.surfaceElevated,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              16 + MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Rejoindre une Fusion',
                  style: FunetTypography.titleMedium(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Code (ex. FUS-4821)',
                  ),
                ),
                const SizedBox(height: 14),
                FunetButton(
                  label: 'Rejoindre',
                  expanded: true,
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                ),
              ],
            ),
          );
        },
      );
    } finally {
      controller.dispose();
    }
    if (!context.mounted || code == null || code.isEmpty) return;
    FusionSetupPage.open(context, joinCode: code);
  }

  static void _showScheduleSheet(BuildContext context) {
    var when = 'Demain · 19:00';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Programmer une Fusion',
                      style: FunetTypography.titleMedium(),
                    ),
                    const SizedBox(height: 12),
                    for (final slot in const [
                      'Aujourd’hui · 21:00',
                      'Demain · 19:00',
                      'Samedi · 16:30',
                    ])
                      RadioListTile<String>(
                        value: slot,
                        groupValue: when,
                        onChanged: (v) => setLocal(() => when = v ?? when),
                        title: Text(slot),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const SizedBox(height: 8),
                    FunetButton(
                      label: 'Confirmer',
                      expanded: true,
                      onPressed: () {
                        Navigator.pop(ctx);
                        _snack(
                          context,
                          'Fusion programmée · $when (démo).',
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void _showHistorySheet(BuildContext context) {
    const items = [
      ('Fusion vidéo · 4 pers.', 'Hier · 28 min'),
      ('Fusion vocale · 2 pers.', 'Lun · 12 min'),
      ('Fusion vidéo · 7 pers.', 'Sam · 45 min'),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Text('Historique', style: FunetTypography.titleMedium()),
              ),
              for (final item in items)
                ListTile(
                  leading: FunetIcon(
                    FunetSymbols.history,
                    color: FunetColorRoles.neutralIcon,
                  ),
                  title: Text(item.$1),
                  subtitle: Text(item.$2),
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      FusionSetupPage.open(context);
                    },
                    child: const Text('Relancer'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HubAction extends StatelessWidget {
  const _HubAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FunetCard(
        pressable: true,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: FunetSurfaces.panelDecoration(
                radius: BorderRadius.circular(12),
              ),
              child: Center(
                child: FunetIcon(icon, color: FunetColorRoles.neutralIcon),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: FunetTypography.labelLarge()),
                  Text(subtitle, style: FunetTypography.labelSmall()),
                ],
              ),
            ),
            const FunetIcon(
              FunetSymbols.chevronRight,
              color: FunetColorRoles.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
