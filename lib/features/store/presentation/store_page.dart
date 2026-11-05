import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/chat_settings_data.dart';
import 'package:funet/core/settings/data/discover_settings_data.dart';
import 'package:funet/core/settings/data/flow_settings_data.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/settings/data/home_settings_data.dart';
import 'package:funet/core/settings/data/moi_settings_data.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/features/auth/funet_auth_session.dart';
import 'package:funet/features/channels/channel_navigation.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';
import 'package:funet/features/store/presentation/discovert_favorites_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';
import 'package:funet/features/store/presentation/funet_trust_center_page.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const StorePage(),
      ),
    );
  }

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final _searchController = TextEditingController();
  var _searching = false;
  var _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        _query = '';
      }
    });
  }

  static const _moiItem = FunetSettingItem(
    icon: FunetSymbols.person,
    label: 'Profil & activité',
    description: 'Visibilité, abonnés, contenus sauvegardés',
    options: [],
    onTap: openMoiSettings,
  );

  static List<FunetSettingItem> _spaceItems() => [
        for (final config in [
          homeSettingsConfig,
          flowSettingsConfig,
          discoverSettingsConfig,
          chatSettingsConfig,
          fusionSettingsConfig,
        ])
          FunetSettingItem(
            icon: config.featureIcon,
            label: config.featureTitle,
            description: config.featureSubtitle,
            options: const [],
            onTap: (ctx) => FunetSettingsHubPage.open(ctx, config),
          ),
      ];

  /// Exactement 3 blocs après le profil (Telegram-style dense).
  List<FunetSettingSection> _sections() {
    final byLabel = <String, FunetSettingItem>{
      for (final section in storeSettingsSections)
        for (final item in section.items) item.label: item,
    };

    FunetSettingItem required(String label) {
      final item = byLabel[label];
      assert(item != null, 'Paramètre manquant: $label');
      return item!;
    }

    // --- Bloc 1 : paramètres principaux (une seule carte continue) ---
    final main = <FunetSettingItem>[
      _moiItem,
      required('Paramètres du compte'),
      required('Personnalisation du profil'),
      required('Gestion des Chaînes'),
      required('Langue'),
      required('Accessibilité'),
      required('Confidentialité'),
      required('Sécurité'),
      required('Notifications globales'),
      required('Publications enregistrées'),
      required('Discovert favoris'),
      required('Téléchargements'),
      ..._spaceItems(),
      required('Assistant IA'),
      required('Monétisation & créateurs'),
      required('Centre de confiance'),
    ];

    // --- Bloc 2 : aide — une tuile par action (source : Support & aide) ---
    // Pas de 4ᵉ tuile « Support & aide » : elle dupliquait les 3 destinations.
    final support = required('Support & aide');
    final help = <FunetSettingItem>[
      FunetSettingItem(
        icon: FunetSymbols.help,
        label: 'FAQ',
        description: 'Questions fréquentes FUNET',
        options: support.options
            .where((o) => o.label == 'FAQ')
            .toList(growable: false),
      ),
      FunetSettingItem(
        icon: Icons.support_agent_rounded,
        label: 'Contacter le support',
        description: 'Assistance FUNET',
        options: support.options
            .where((o) => o.label == 'Contacter le support')
            .toList(growable: false),
      ),
      FunetSettingItem(
        icon: Icons.report_outlined,
        label: 'Signaler un problème',
        description: 'Signalement et retour',
        options: support.options
            .where((o) => o.label == 'Signaler un problème')
            .toList(growable: false),
      ),
    ];

    // --- Bloc 3 : connexion / comptes (sans faux multi-compte) ---
    final session = <FunetSettingItem>[
      const FunetSettingItem(
        icon: Icons.devices_rounded,
        label: 'Sessions actives',
        description: 'Appareils connectés à FUNET',
        options: [
          FunetSettingOption(
            label: 'Cet appareil',
            subtitle: 'Session en cours',
            type: FunetSettingControlType.navigation,
          ),
          FunetSettingOption(
            label: 'Autres appareils',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      const FunetSettingItem(
        icon: Icons.person_add_alt_1_rounded,
        label: 'Ajouter un compte',
        description: 'Multi-compte non disponible pour le moment',
        options: [
          FunetSettingOption(
            label: 'Disponibilité',
            subtitle:
                'FUNET ne gère pas encore plusieurs comptes sur le même appareil. '
                'Utilisez « Se déconnecter » puis reconnectez-vous avec un autre identifiant.',
            type: FunetSettingControlType.navigation,
          ),
        ],
      ),
      FunetSettingItem(
        icon: Icons.logout_rounded,
        label: 'Se déconnecter',
        description: 'Fermer la session sur cet appareil',
        options: const [],
        onTap: _confirmLogout,
      ),
      FunetSettingItem(
        icon: Icons.delete_outline_rounded,
        label: 'Supprimer le compte',
        description: 'Action définitive — confirmation requise',
        options: const [],
        onTap: _confirmDeleteAccount,
      ),
    ];

    return [
      FunetSettingSection(title: '', items: main),
      FunetSettingSection(title: 'Aide et informations', items: help),
      FunetSettingSection(title: 'Connexion et comptes', items: session),
    ];
  }

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FunetSettingsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Se déconnecter ?',
          style: TextStyle(
            color: FunetSettingsColors.title,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Vous pourrez vous reconnecter à tout moment. '
          'Vos contenus restent sur votre compte FUNET. '
          'Cette action ne supprime pas votre compte.',
          style: TextStyle(
            color: FunetSettingsColors.subtitle,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Ferme la session AuthGate — aucune suppression de données.
              FunetAuthSession.instance.signOut();
            },
            child: const Text(
              'Se déconnecter',
              style: TextStyle(color: FunetSettingsColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FunetSettingsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          'Supprimer le compte ?',
          style: TextStyle(
            color: FunetSettingsColors.danger,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'La suppression définitive n’est pas encore disponible dans cette '
          'version. Contactez le support FUNET si vous souhaitez poursuivre. '
          'Pour quitter seulement cet appareil, utilisez « Se déconnecter ».',
          style: TextStyle(
            color: FunetSettingsColors.subtitle,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _onItemTap(BuildContext context, FunetSettingItem item) {
    if (item.onTap != null) {
      item.onTap!(context);
      return;
    }
    if (item.label == 'Discovert favoris') {
      DiscovertFavoritesPage.open(context);
      return;
    }
    if (item.label.contains('confiance') ||
        item.label.contains('Confiance') ||
        item.label.contains('intégrité') ||
        item.label.contains('Intégrité')) {
      FunetTrustCenterPage.open(context);
      return;
    }
    if (item.label.contains('paiement') ||
        item.label.contains('Paiement') ||
        item.label.contains('premium') ||
        item.label.contains('Premium') ||
        item.label.contains('Monétisation')) {
      FunetPaymentsHubPage.open(context);
      return;
    }
    FunetSettingDetailPage.open(
      context,
      title: item.label,
      description: item.description,
      options: item.options,
      icon: item.icon,
      iconColor: FunetSettingsColors.forSetting(
        icon: item.icon,
        label: item.label,
      ),
    );
  }

  String _statusLabel(UserProfile user) {
    if (user.subscriptionType == SubscriptionType.premium) return 'Premium';
    if (user.online) return 'En ligne';
    return 'FUNET';
  }

  @override
  Widget build(BuildContext context) {
    return FunetSettingsScaffold(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FunetSettingsHeader(
            title: 'Paramètres',
            subtitle: 'Centre de paramètres FUNET',
            onBack: () => FunetBackNavigation.pop(context),
            onSearch: _toggleSearch,
            onChannels: () => ChannelNavigation.openMyChannels(context),
          ),
          if (_searching)
            FunetSettingsSearchField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_query.trim().isEmpty)
            ListenableBuilder(
              listenable: FunetCurrentUserStore.instance,
              builder: (context, _) {
                final user = FunetCurrentUserStore.instance.user;
                final location = [
                  if (user.city.trim().isNotEmpty) user.city.trim(),
                  if (user.country.trim().isNotEmpty) user.country.trim(),
                ].join(' · ');
                final info = user.bio.trim().isNotEmpty
                    ? user.bio.trim()
                    : (location.isNotEmpty ? location : null);

                return FunetSettingsAppear(
                  index: 0,
                  child: FunetSettingsProfileHeader(
                    avatar: FunetAvatar(
                      imageUrl: user.profilePhotoUrl,
                      userId: user.id,
                      size: 108,
                      online: user.online,
                    ),
                    name: user.displayName,
                    username: user.handle,
                    subtitle: info,
                    statusLabel: _statusLabel(user),
                    onTap: () => UserProfilePage.open(context, user),
                  ),
                );
              },
            ),
          FunetSettingsSectionList(
            sections: _sections(),
            query: _query,
            onItemTap: _onItemTap,
            showDividers: false,
          ),
        ],
      ),
    );
  }
}
