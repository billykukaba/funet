import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';

const fusionSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Fusion',
  featureSubtitle: 'Appels sociaux · vocal & vidéo',
  featureIcon: Icons.hub_outlined,
  badge: 'Univers FUNET unique',
  sections: [
    FunetSettingSection(
      title: 'Mode Fusion',
      items: [
        FunetSettingItem(
          icon: Icons.record_voice_over_outlined,
          label: 'Type Fusion par défaut',
          description: 'Vocal ou vidéo au lancement',
          options: [
            FunetSettingOption(
              label: 'Mode par défaut',
              type: FunetSettingControlType.choice,
              choices: ['Vocal', 'Vidéo', 'Dernier utilisé'],
              defaultChoice: 'Vocal',
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.groups_outlined,
          label: 'Participants',
          description: 'Taille des sessions Fusion',
          options: [
            FunetSettingOption(
              label: 'Nombre max de personnes',
              type: FunetSettingControlType.choice,
              choices: ['3', '5', '8', '12'],
              defaultChoice: '5',
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Permissions',
      items: [
        FunetSettingItem(
          icon: Icons.admin_panel_settings_outlined,
          label: 'Permissions',
          description: 'Qui peut rejoindre vos Fusion',
          options: [
            FunetSettingOption(
              label: 'Qui peut rejoindre',
              type: FunetSettingControlType.choice,
              choices: ['Invités uniquement', 'Abonnés', 'Lien ouvert'],
              defaultChoice: 'Invités uniquement',
            ),
            FunetSettingOption(
              label: 'Approbation créateur',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.star_outline,
          label: 'Mode créateur',
          description: 'Priorité visuelle dans la session',
          options: [
            FunetSettingOption(
              label: 'Priorité visuelle créateur',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Épingler le créateur',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Effets IA',
      items: [
        FunetSettingItem(
          icon: Icons.auto_awesome,
          label: 'Effets IA Fusion',
          description: 'Audio et caméra intelligents',
          options: [
            FunetSettingOption(
              label: 'Réduction de bruit IA',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Focus vocal',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Caméra intelligente',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Éclairage auto',
              type: FunetSettingControlType.toggle,
            ),
          ],
        ),
      ],
    ),
  ],
);

void openFusionSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, fusionSettingsConfig);
}
