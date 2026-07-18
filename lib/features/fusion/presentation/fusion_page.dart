import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_hero_illustration.dart';

class FusionPage extends StatelessWidget {
  const FusionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: const Text('Fusion'),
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
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const GlassCard(
                  child: Row(
                    children: [
                      FunetIcon(FunetSymbols.fusion),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Communication vocale & vidéo spontanée — sans groupes traditionnels',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Expanded(child: FusionHeroIllustration()),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => FusionSetupPage.open(context),
                  icon: const FunetIcon(FunetSymbols.fusion),
                  label: const Text('Démarrer une Fusion'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: FunetColors.cyan.withOpacity(0.22),
                    foregroundColor: FunetColors.cyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Mobile: 7 participants max · Desktop: 15',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
