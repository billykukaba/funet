import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/omni/presentation/omni_creative_studio_page.dart';
import 'package:funet/features/omni/presentation/omni_mission_page.dart';
import 'package:funet/features/omni/presentation/omni_perception_control_page.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';

final homeFeatureSettingsSections = [
  const FunetSettingSection(
    title: 'Feed',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.dynamicFeed,
        label: 'Personnalisation du feed',
        description: 'Ordre et contenu affiché',
        options: [
          FunetSettingOption(
            label: 'Ordre des publications',
            type: FunetSettingControlType.choice,
            choices: ['Récent', 'Populaire', 'Pour vous'],
            defaultChoice: 'Pour vous',
          ),
          FunetSettingOption(
            label: 'Contenu recommandé',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Masquer les reposts',
            type: FunetSettingControlType.toggle,
          ),
        ],
      ),
    ],
  ),
  const FunetSettingSection(
    title: 'Stories',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.autoStories,
        label: 'Stories',
        description: 'Visibilité et interactions',
        options: [
          FunetSettingOption(
            label: 'Qui peut voir mes stories',
            type: FunetSettingControlType.choice,
            choices: ['Tout le monde', 'Abonnés', 'Amis proches'],
            defaultChoice: 'Abonnés',
          ),
          FunetSettingOption(
            label: 'Réponses autorisées',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Durée d\'affichage',
            type: FunetSettingControlType.choice,
            choices: ['12 h', '24 h', '48 h'],
            defaultChoice: '24 h',
          ),
        ],
      ),
    ],
  ),
  const FunetSettingSection(
    title: 'Notifications Home',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.notificationsActive,
        label: 'Notifications Home',
        description: 'Likes, commentaires, abonnements',
        options: [
          FunetSettingOption(
            label: 'Likes',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Commentaires',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Nouveaux abonnements',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Apparence',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.wallpaper,
        label: 'Fond personnalisé',
        description: 'Couleur, wallpaper ou photo',
        options: [],
        onTap: (ctx) => BackgroundCustomizationPage.open(
          ctx,
          scope: FunetBackgroundScope.home,
        ),
      ),
      const FunetSettingItem(
        icon: FunetSymbols.colorLens,
        label: 'Thème & apparence',
        description: 'Thème sombre unique',
        options: [
          FunetSettingOption(
            label: 'Thème sombre',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Accent or',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Animations immersives',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Police',
            type: FunetSettingControlType.choice,
            choices: ['Système', 'Compacte', 'Large'],
            defaultChoice: 'Système',
          ),
        ],
      ),
    ],
  ),
  const FunetSettingSection(
    title: 'Perception OMNI',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.visibility,
        label: 'Perception et consentement',
        description: 'Caméra, microphone, signaux et contrôles',
        options: [],
        onTap: OmniPerceptionControlPage.open,
      ),
    ],
  ),
  const FunetSettingSection(
    title: 'Création OMNI',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.videocam,
        label: 'Studio créatif',
        description: 'Brief, plan et suivi de job',
        options: [],
        onTap: OmniCreativeStudioPage.open,
      ),
    ],
  ),
  const FunetSettingSection(
    title: 'Missions OMNI',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.history,
        label: 'Missions autonomes',
        description: 'Objectif, état et permissions',
        options: [],
        onTap: OmniMissionPage.open,
      ),
    ],
  ),
];

/// Hub Home : uniquement feed, stories, notifs Home, apparence Home et OMNI.
/// Les paramètres globaux restent dans le centre Paramètres (store_settings_data).
FunetSettingsHubConfig get homeSettingsConfig => FunetSettingsHubConfig(
      featureTitle: 'Home',
      featureSubtitle: 'Feed, stories & expérience d\'accueil',
      featureIcon: FunetSymbols.home,
      sections: List<FunetSettingSection>.from(homeFeatureSettingsSections),
    );

void openHomeSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, homeSettingsConfig);
}
