import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_icons.dart';

const flowSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Flow',
  featureSubtitle: 'Vidéos courtes, lives & algorithme',
  featureIcon: FunetSymbols.playCircle,
  sections: [
    FunetSettingSection(
      title: 'Lecture vidéo',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.highQuality,
          label: 'Qualité vidéo',
          description: 'Auto, HD ou économie de données',
          options: [
            FunetSettingOption(
              label: 'Mode qualité',
              type: FunetSettingControlType.choice,
              choices: ['Auto', 'HD', 'Économie données'],
              defaultChoice: 'Auto',
            ),
          ],
        ),
        FunetSettingItem(
          icon: FunetSymbols.playArrow,
          label: 'Lecture automatique',
          description: 'Démarrage des clips au scroll',
          options: [
            FunetSettingOption(
              label: 'Lecture auto Flow',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Son par défaut',
              type: FunetSettingControlType.toggle,
            ),
          ],
        ),
        FunetSettingItem(
          icon: FunetSymbols.dataSaver,
          label: 'Économie de données',
          description: 'Réduire la consommation mobile',
          options: [
            FunetSettingOption(
              label: 'Mode économie',
              type: FunetSettingControlType.toggle,
            ),
            FunetSettingOption(
              label: 'Préchargement limité',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Lives',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.sensors,
          label: 'Lives',
          description: 'Streams et notifications',
          options: [
            FunetSettingOption(
              label: 'Durée max live',
              type: FunetSettingControlType.choice,
              choices: ['1 h', '2 h', '4 h', 'Illimité'],
              defaultChoice: '2 h',
            ),
            FunetSettingOption(
              label: 'Notifications lives',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Alertes créateurs suivis',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Contenu & algorithme',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.visibilityOff,
          label: 'Contenus sensibles',
          description: 'Filtrage et avertissements',
          options: [
            FunetSettingOption(
              label: 'Filtrer contenus sensibles',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Avertissement avant lecture',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
        FunetSettingItem(
          icon: FunetSymbols.tune,
          label: 'Algorithme vidéo',
          description: 'Intérêts et préférences Flow',
          options: [
            FunetSettingOption(
              label: 'Centres d\'intérêt',
              type: FunetSettingControlType.navigation,
              subtitle: 'Musique, sport, tech, art…',
            ),
            FunetSettingOption(
              label: 'Moins de contenus similaires',
              type: FunetSettingControlType.action,
              actionLabel: 'Réinitialiser les suggestions',
            ),
            FunetSettingOption(
              label: 'Priorité créateurs suivis',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
  ],
);

void openFlowSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, flowSettingsConfig);
}
