import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';

final chatSettingsConfig = FunetSettingsHubConfig(
  featureTitle: 'Chat',
  featureSubtitle: 'Messages, appels & confidentialité',
  featureIcon: FunetSymbols.chatBubble,
  sections: [
    FunetSettingSection(
      title: 'Apparence Chat',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.wallpaper,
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
      title: 'Mode de messagerie',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.lock,
          label: 'Publique ou sécurisée',
          description:
              'Un seul mode actif. Les invitations apparaissent dans S’abonner.',
          options: [],
          onTap: (ctx) => FunetMessagingModePage.open(ctx),
        ),
      ],
    ),
    const FunetSettingSection(
      title: 'Confidentialité',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.lock,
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
    const FunetSettingSection(
      title: 'Appels',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.call,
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
    const FunetSettingSection(
      title: 'Messages',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.markEmailRead,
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
          icon: FunetSymbols.backup,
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
    const FunetSettingSection(
      title: 'Audio & notifications',
      items: [
        FunetSettingItem(
          icon: FunetSymbols.graphicEq,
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
          icon: FunetSymbols.notifications,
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
