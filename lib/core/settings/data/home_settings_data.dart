import 'package:flutter/material.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';

final homeFeatureSettingsSections = [
  FunetSettingSection(
    title: 'Feed',
    items: [
      FunetSettingItem(
        icon: Icons.dynamic_feed_outlined,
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
  FunetSettingSection(
    title: 'Stories',
    items: [
      FunetSettingItem(
        icon: Icons.auto_stories_outlined,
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
  FunetSettingSection(
    title: 'Notifications Home',
    items: [
      FunetSettingItem(
        icon: Icons.notifications_active_outlined,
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
        icon: Icons.wallpaper_outlined,
        label: 'Fond personnalisé',
        description: 'Couleur, wallpaper ou photo',
        options: [],
        onTap: (ctx) => BackgroundCustomizationPage.open(
          ctx,
          scope: FunetBackgroundScope.home,
        ),
      ),
      FunetSettingItem(
        icon: Icons.color_lens_outlined,
        label: 'Thème & apparence',
        description: 'Blanc, or & noir premium',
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
];

FunetSettingsHubConfig get homeSettingsConfig => FunetSettingsHubConfig(
      featureTitle: 'Home',
      featureSubtitle: 'Feed, stories & expérience d\'accueil',
      featureIcon: Icons.home_outlined,
      badge: 'Inclut FUNET Store',
      sections: [
        ...homeFeatureSettingsSections,
        ...storeSettingsSections,
      ],
    );

void openHomeSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, homeSettingsConfig);
}
