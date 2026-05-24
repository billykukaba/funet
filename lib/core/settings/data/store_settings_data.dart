import 'package:flutter/material.dart';
import 'package:funet/core/settings/funet_setting_models.dart';

const storeSettingsSections = [
  FunetSettingSection(
    title: 'Compte & profil',
    items: [
      FunetSettingItem(
        icon: Icons.person_outline,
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
          FunetSettingOption(
            label: 'Sessions actives',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: Icons.palette_outlined,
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
    ],
  ),
  FunetSettingSection(
    title: 'Confidentialité & sécurité',
    items: [
      FunetSettingItem(
        icon: Icons.lock_outline,
        label: 'Confidentialité',
        description: 'Visibilité et messages',
        options: [
          FunetSettingOption(
            label: 'Compte public',
            type: FunetSettingControlType.toggle,
            defaultOn: true,
          ),
          FunetSettingOption(
            label: 'Messages sécurisés',
            type: FunetSettingControlType.toggle,
          ),
          FunetSettingOption(
            label: 'Utilisateurs bloqués',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: Icons.shield_outlined,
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
      FunetSettingItem(
        icon: Icons.notifications_outlined,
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
    title: 'FUNET Intelligence',
    items: [
      FunetSettingItem(
        icon: Icons.auto_awesome,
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
        icon: Icons.monetization_on_outlined,
        label: 'Monétisation & créateurs',
        description: 'Revenus et abonnements',
        options: [
          FunetSettingOption(
            label: 'Tableau de bord',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Paiements',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Offres premium',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
    ],
  ),
  FunetSettingSection(
    title: 'Contenu sauvegardé',
    items: [
      FunetSettingItem(
        icon: Icons.bookmark_outline,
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
        icon: Icons.star_outline,
        label: 'Discovert favoris',
        description: 'Événements sauvegardés',
        options: [],
      ),
      FunetSettingItem(
        icon: Icons.download_outlined,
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
    title: 'Système',
    items: [
      FunetSettingItem(
        icon: Icons.language,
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
        icon: Icons.accessibility_new,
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
      FunetSettingItem(
        icon: Icons.help_outline,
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
