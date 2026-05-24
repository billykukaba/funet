import 'package:flutter/material.dart';

import 'package:funet/core/interactions/funet_interactions.dart';

import 'package:funet/core/theme/funet_colors.dart';

import 'package:funet/core/widgets/glass_card.dart';

import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';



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
            icon: const Icon(Icons.tune),
            tooltip: 'Paramètres Fusion',
          ),

          IconButton(

            onPressed: () => FunetInteractions.openSearch(

              context,

              scope: FunetSearchScope.fusion,

            ),

            icon: const Icon(Icons.search),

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

                  Icon(Icons.hub),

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

            Expanded(

              child: GridView.builder(

                itemCount: 5,

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

                  crossAxisCount: 2,

                  crossAxisSpacing: 10,

                  mainAxisSpacing: 10,

                  childAspectRatio: 1.1,

                ),

                itemBuilder: (_, index) {

                  final isHost = index == 0;

                  return ClipRRect(

                    borderRadius: BorderRadius.circular(16),

                    child: Stack(

                      fit: StackFit.expand,

                      children: [

                        Image.network(

                          'https://picsum.photos/seed/fusion-preview-$index/500/500',

                          fit: BoxFit.cover,

                        ),

                        if (isHost)

                          DecoratedBox(

                            decoration: BoxDecoration(

                              border: Border.all(

                                color: FunetColors.cyan.withOpacity(0.5),

                                width: 2,

                              ),

                            ),

                          ),

                        Align(

                          alignment: Alignment.bottomLeft,

                          child: Container(

                            margin: const EdgeInsets.all(8),

                            padding: const EdgeInsets.symmetric(

                              horizontal: 8,

                              vertical: 4,

                            ),

                            decoration: BoxDecoration(

                              color: Colors.black54,

                              borderRadius: BorderRadius.circular(8),

                            ),

                            child: Text(

                              isHost ? 'Hôte (vous)' : 'Participant $index',

                              style: TextStyle(

                                fontSize: 11,

                                fontWeight: FontWeight.w700,

                                color: isHost ? FunetColors.cyan : Colors.white,

                              ),

                            ),

                          ),

                        ),

                      ],

                    ),

                  );

                },

              ),

            ),

            const SizedBox(height: 12),

            FilledButton.icon(

              onPressed: () => FusionSetupPage.open(context),

              icon: const Icon(Icons.hub),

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


