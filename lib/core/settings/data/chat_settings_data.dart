import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';

final chatSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Chat',
  featureSubtitle: 'Messages, appels & confidentialité',
  featureIcon: Icons.chat_bubble_outline,
  sections: [
    FunetSettingSection(
      title: 'Apparence Chat',
      items: [
        FunetSettingItem(
          icon: Icons.wallpaper_outlined,
          label: 'Fond personnalisé',
          description: 'Couleur, wallpaper ou photo',
          options: [],
          onTap: (ctx) => BackgroundCustomizationPage.open(
            ctx,
            scope: FunetBackgroundScope.chat,
          ),
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Confidentialité',
      items: [
        FunetSettingItem(
          icon: Icons.lock_outline,
          label: 'Qui peut m\'écrire',
          description: 'Contrôle des messages entrants',
          options: [
            FunetSettingOption(
              label: 'Messages de',
              type: FunetSettingControlType.choice,
              choices: ['Tout le monde', 'Abonnés', 'Personne'],
              defaultChoice: 'Tout le monde',
            ),
            FunetSettingOption(
              label: 'Demandes en attente',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Appels',
      items: [
        FunetSettingItem(
          icon: Icons.call_outlined,
          label: 'Appels',
          description: 'Vocal et vidéo',
          options: [
            FunetSettingOption(
              label: 'Appels vocaux auto',
              type: FunetSettingControlType.toggle,
            ),
            FunetSettingOption(
              label: 'Appels vidéo auto',
              type: FunetSettingControlType.toggle,
            ),
            FunetSettingOption(
              label: 'Appels des contacts uniquement',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Messages',
      items: [
        FunetSettingItem(
          icon: Icons.mark_email_read_outlined,
          label: 'Messages',
          description: 'Accusés et sauvegarde',
          options: [
            FunetSettingOption(
              label: 'Accusés de lecture',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Sauvegarde des messages',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Téléchargement média auto',
              type: FunetSettingControlType.choice,
              choices: ['Wi-Fi uniquement', 'Toujours', 'Jamais'],
              defaultChoice: 'Wi-Fi uniquement',
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.backup_outlined,
          label: 'Historique & sauvegarde',
          description: 'Backup cloud FUNET',
          options: [
            FunetSettingOption(
              label: 'Sauvegarde cloud',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Exporter l\'historique',
              type: FunetSettingControlType.action,
              actionLabel: 'Exporter',
            ),
          ],
        ),
      ],
    ),
    FunetSettingSection(
      title: 'Audio & notifications',
      items: [
        FunetSettingItem(
          icon: Icons.graphic_eq,
          label: 'Audio',
          description: 'Qualité vocale et bruit',
          options: [
            FunetSettingOption(
              label: 'Qualité vocale',
              type: FunetSettingControlType.choice,
              choices: ['Standard', 'HD', 'Ultra'],
              defaultChoice: 'HD',
            ),
            FunetSettingOption(
              label: 'Réduction de bruit',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
        FunetSettingItem(
          icon: Icons.notifications_outlined,
          label: 'Notifications Chat',
          description: 'Alertes messages',
          options: [
            FunetSettingOption(
              label: 'Messages directs',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Mentions',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
            FunetSettingOption(
              label: 'Communautés',
              type: FunetSettingControlType.toggle,
              defaultOn: true,
            ),
          ],
        ),
      ],
    ),
  ],
);

void openChatSettings(BuildContext context) {
  FunetSettingsHubPage.open(context, chatSettingsConfig);
}
