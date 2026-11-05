import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/channels/channel_navigation.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';

final storeSettingsSections = [
  FunetSettingSection(
    title: 'Compte',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.person,
        label: 'Paramètres du compte',
        description: 'Identité, e-mail, mot de passe',
        options: [
          FunetSettingOption(
            label: 'Modifier le profil',
            subtitle: 'Nom, photo, bio',
            type: FunetSettingControlType.action,
            actionLabel: 'Ouvrir l\'éditeur',
          ),
          FunetSettingOption(
            label: 'Changer le mot de passe',
            type: FunetSettingControlType.action,
            actionLabel: 'Mettre à jour',
          ),
          // Sessions : uniquement dans le bloc Connexion (StorePage), pas ici.
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.palette,
        label: 'Personnalisation du profil',
        description: 'Bio, liens, mise en avant',
        options: [
          FunetSettingOption(
            label: 'Photo de profil',
            type: FunetSettingControlType.action,
            actionLabel: 'Changer',
          ),
          FunetSettingOption(
            label: 'Bannière',
            type: FunetSettingControlType.action,
            actionLabel: 'Modifier',
          ),
          FunetSettingOption(
            label: 'Bio & liens',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.badge,
        label: 'Gestion des Chaînes',
        description:
            'Pages professionnelles — créer et gérer vos Chaînes FUNET',
        options: const [],
        onTap: ChannelNavigation.openMyChannels,
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Apparence',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.language,
        label: 'Langue',
        description: 'Interface FUNET',
        options: [
          FunetSettingOption(
            label: 'Langue de l\'interface',
            type: FunetSettingControlType.choice,
            choices: ['Français', 'English', '日本語'],
            defaultChoice: 'Français',
          ),
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.accessibility,
        label: 'Accessibilité',
        description: 'Confort de lecture',
        options: [
          FunetSettingOption(
            label: 'Taille du texte',
            type: FunetSettingControlType.choice,
            choices: ['Petit', 'Normal', 'Grand'],
            defaultChoice: 'Normal',
          ),
          FunetSettingOption(
            label: 'Contraste élevé',
            type: FunetSettingControlType.toggle,
          ),
          FunetSettingOption(
            label: 'Réduction animations',
            type: FunetSettingControlType.toggle,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Confidentialité et sécurité',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.lock,
        label: 'Confidentialité',
        description: 'Visibilité et messages',
        options: [
          FunetSettingOption(
            label: 'Compte public ou privé',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Mode de messagerie',
            subtitle: 'Publique ou sécurisée — un seul actif',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Utilisateurs bloqués',
            type: FunetSettingControlType.navigation,
          ),
        ],
        onTap: (ctx) => FunetMessagingModePage.open(ctx),
      ),
      FunetSettingItem(
        icon: FunetSymbols.shield,
        label: 'Sécurité',
        description: 'Protection du compte',
        options: [
          FunetSettingOption(
            label: 'Authentification 2FA',
            type: FunetSettingControlType.toggle,
          ),
          FunetSettingOption(
            label: 'Appareils de confiance',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Alertes connexion',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Communication',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.notifications,
        label: 'Notifications globales',
        description: 'Alertes et push FUNET',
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
            label: 'Lives & Discovert',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Données',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.bookmark,
        label: 'Publications enregistrées',
        description: 'Vos favoris',
        options: [
          FunetSettingOption(
            label: 'Photos',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Vidéos',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'FuText',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.star,
        label: 'Discovert favoris',
        description: 'Événements sauvegardés',
        options: [],
      ),
      FunetSettingItem(
        icon: FunetSymbols.download,
        label: 'Téléchargements',
        description: 'Fichiers sur l\'appareil',
        options: [
          FunetSettingOption(
            label: 'Photos',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Vidéos',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Flow clips',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Discovert',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'FUNET Intelligence',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.autoAwesome,
        label: 'Assistant IA',
        description: 'Copilote créateur FUNET',
        options: [
          FunetSettingOption(
            label: 'Suggestions de contenu',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Analyse de tendances',
            type: FunetSettingControlType.toggle,
          ),
          FunetSettingOption(
            label: 'Réponses automatiques',
            type: FunetSettingControlType.toggle,
          ),
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.monetization,
        label: 'Monétisation & créateurs',
        description: 'Premium 10 USD uniquement — pas d’achat de métriques',
        options: [
          FunetSettingOption(
            label: 'Abonnement Premium',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Paiements',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: FunetSymbols.shield,
        label: 'Centre de confiance',
        description: 'Vues et likes réels · transparence Premium',
        options: [],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Aide',
    items: [
      FunetSettingItem(
        icon: FunetSymbols.help,
        label: 'Support & aide',
        description: 'Assistance FUNET',
        options: [
          FunetSettingOption(
            label: 'FAQ',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Contacter le support',
            type: FunetSettingControlType.action,
            actionLabel: 'Envoyer un message',
          ),
          FunetSettingOption(
            label: 'Signaler un problème',
            type: FunetSettingControlType.action,
            actionLabel: 'Signaler',
          ),
        ],
      ),
    ],
  ),
];
