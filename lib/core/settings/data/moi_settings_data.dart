import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';

const moiSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Moi',
  featureSubtitle: 'Profil, visibilité & activité',
  featureIcon: Icons.person_outline,
  sections: [
    FunetSettingSection(
      title: 'Profil',
      items: [
        FunetSettingItem(
          icon: Icons.badge_outlined,
          label: 'Personnalisation profil',
          description: 'Bio, style et badges',
          options: [
            FunetSettingOption(
              label: 'Modifier la bio',
              type: FunetSettingControlType.action,
              actionLabel: 'Éditer',
            ),
            FunetSettingOption(
              label: 'Style du profil',
              type: FunetSettingControlType.choice,
              choices: ['Classique', 'Premium', 'Minimal'],
              defaultChoice: 'Premium',
            ),
            FunetSettingOption(
              label: 'Badges affichés',
              type: FunetSettingControlType.navigation,
              subtitle: 'Créateur, Live, Fusion…',
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Visibilité',
      items: [
        FunetSettingItem(
          icon: Icons.visibility_outlined,
          label: 'Visibilité',
          description: 'Contenus populaires & stats',
          options: [
            FunetSettingOption(
              label: 'Afficher contenus populaires',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Statistiques publiques',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.people_outline,
          label: 'Abonnés',
          description: 'Gestion des abonnements',
          options: [
            FunetSettingOption(
              label: 'Liste des abonnés',
              type: FunetSettingControlType.navigation,
            ),
            FunetSettingOption(
              label: 'Abonnements en attente',
              type: FunetSettingControlType.navigation,
            ),
            FunetSettingOption(
              label: 'Notifications nouveaux abonnés',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Contenu & activité',
      items: [
        FunetSettingItem(
          icon: Icons.bookmark_outline,
          label: 'Publications sauvegardées',
          description: 'Vos favoris personnels',
          options: [
            FunetSettingOption(
              label: 'Photos',
              type: FunetSettingControlType.navigation,
            ),
            FunetSettingOption(
              label: 'Vidéos Flow',
              type: FunetSettingControlType.navigation,
            ),
            FunetSettingOption(
              label: 'FuText',
              type: FunetSettingControlType.navigation,
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.history,
          label: 'Historique d\'activité',
          description: 'Interactions récentes',
          options: [
            FunetSettingOption(
              label: 'Historique visible',
              type: FunetSettingControlType.toggle,
            ),
            FunetSettingOption(
              label: 'Effacer l\'historique',
              type: FunetSettingControlType.action,
              actionLabel: 'Effacer',
            ),
          ],
        ),
      ],
    ),
  ],
);

void openMoiSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, moiSettingsConfig);
}
