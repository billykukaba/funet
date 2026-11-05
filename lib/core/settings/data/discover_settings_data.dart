import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Paramètres unifiés Découvrir / Tendances (une seule source de vérité).
const discoverSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Découvrir',
  featureSubtitle: 'Tendances, recherche & classement',
  featureIcon: FunetSymbols.publicGlobe,
  sections: [
    FunetSettingSection(
      title: 'Tendances',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.explore,
          label: 'Personnalisation Tendances',
          description: 'Portée, période et catégories',
          options: [
            FunetSettingOption(
              label: 'Portée par défaut',
              type: FunetSettingControlType.choice,
              choices: ['Monde', 'Pays', 'Région', 'Local'],
              defaultChoice: 'Monde',
            ),
            FunetSettingOption(
              label: 'Période par défaut',
              type: FunetSettingControlType.choice,
              choices: [
                'Maintenant',
                'Aujourd’hui',
                'Cette semaine',
                'Ce mois',
              ],
              defaultChoice: 'Maintenant',
            ),
            FunetSettingOption(
              label: 'Inclure sujets sensibles',
              type: FunetSettingControlType.toggle,
            ),
            FunetSettingOption(
              label: 'Afficher les non vérifiés',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
        FunetSettingItem(
          icon: FunetSymbols.dynamicFeed,
          label: 'Feed Tendances',
          description: 'Mise à jour et affichage',
          options: [
            FunetSettingOption(
              label: 'Actualisation automatique',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Mode liste par défaut',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Résumés OMNI',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Recherche',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.search,
          label: 'Recherche Découvrir',
          description: 'Historique et suggestions',
          options: [
            FunetSettingOption(
              label: 'Suggestions de recherche',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Mémoriser les recherches',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Classement',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.leaderboard,
          label: 'Classement',
          description: 'Visibilité et portée',
          options: [
            FunetSettingOption(
              label: 'Afficher mon rang',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Portée du classement',
              type: FunetSettingControlType.choice,
              choices: ['Monde', 'Pays', 'Amis'],
              defaultChoice: 'Monde',
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Notifications',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.notificationsActive,
          label: 'Alertes tendances',
          description: 'Sujets qui progressent',
          options: [
            FunetSettingOption(
              label: 'Nouvelles tendances',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Sujets suivis',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
  ],
);

void openDiscoverSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, discoverSettingsConfig);
}
