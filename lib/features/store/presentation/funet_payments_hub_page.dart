import 'package:flutter/material.dart';
import 'package:funet/core/commerce/commerce_models.dart';
import 'package:funet/core/commerce/premium_subscription.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/store/presentation/funet_trust_center_page.dart';
import 'package:funet/features/store/presentation/promotion_dashboard_page.dart';

/// Hub Abonnement & paiements — aucun paiement succeeded côté client.
class FunetPaymentsHubPage extends StatefulWidget {
  const FunetPaymentsHubPage({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FunetPaymentsHubPage()),
    );
  }

  @override
  State<FunetPaymentsHubPage> createState() => _FunetPaymentsHubPageState();
}

class _FunetPaymentsHubPageState extends State<FunetPaymentsHubPage> {
  final _payments = LocalSandboxPaymentRepository.instance;
  var _autoRenew = false;
  PaymentProvider _provider = PaymentProvider.sandbox;

  @override
  Widget build(BuildContext context) {
    final history = _payments.history(MockData.currentUser.id);

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(title: const Text('Abonnement et paiements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _sectionTitle('FUNET Premium'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PremiumCatalog.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${PremiumCatalog.price.display} · ${PremiumCatalog.durationLabel}',
                  style: TextStyle(
                    color: FunetColorRoles.activeNavBorder,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Seul produit payant FUNET. Aucune vue, like, abonné '
                  'ou classement n’est vendu séparément.',
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                for (final b in PremiumCatalog.benefits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const FunetIcon(FunetSymbols.check, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(b)),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'La sécurité, le blocage et le signalement restent gratuits.',
                  style: TextStyle(
                    color: FunetColorRoles.tertiaryText,
                    fontSize: 12,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Renouvellement automatique'),
                  subtitle: Text(
                    _autoRenew
                        ? 'Activé — sera renouvelé chaque mois'
                        : 'Désactivé',
                    style: TextStyle(color: FunetColorRoles.secondaryText),
                  ),
                  value: _autoRenew,
                  onChanged: (v) => setState(() => _autoRenew = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<PaymentProvider>(
                  value: _provider,
                  decoration: const InputDecoration(
                    labelText: 'Moyen de paiement',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final p in PaymentProvider.values)
                      DropdownMenuItem(
                        value: p,
                        child: Text(_providerLabel(p)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _provider = v);
                  },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _startPremiumCheckout,
                  child: const Text('Continuer vers le paiement'),
                ),
                const SizedBox(height: 6),
                Text(
                  _payments.isLiveProviderConnected
                      ? 'Fournisseur connecté'
                      : 'Sandbox local — aucun paiement ne sera marqué réussi.',
                  style: TextStyle(
                    fontSize: 11,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Transparence'),
          ListTile(
            tileColor: FunetColorRoles.neutralSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: const FunetIcon(FunetSymbols.shield),
            title: const Text('Centre de confiance'),
            subtitle: const Text(
              'Vues et likes réels · seul Premium est payant (10 USD)',
            ),
            onTap: () => FunetTrustCenterPage.open(context),
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: FunetColorRoles.neutralSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: const FunetIcon(FunetSymbols.sensors),
            title: const Text('Visibilité Premium'),
            subtitle: const Text(
              'Opportunités de découverte modérées — jamais de fausses métriques',
            ),
            onTap: () => PromotionDashboardPage.open(context),
          ),
          const SizedBox(height: 20),
          _sectionTitle('Historique'),
          if (history.isEmpty)
            Text(
              'Aucune transaction',
              style: TextStyle(color: FunetColorRoles.tertiaryText),
            )
          else
            for (final tx in history)
              ListTile(
                title: Text(tx.label.isEmpty ? tx.productType.name : tx.label),
                subtitle: Text(
                  '${tx.amount.display} · ${_statusLabel(tx.status)}'
                  '${tx.autoRenew ? ' · renouvellement auto' : ''}',
                ),
                trailing: Text(
                  tx.provider.name,
                  style: TextStyle(
                    fontSize: 11,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
              ),
          const SizedBox(height: 12),
          _sectionTitle('Sécurité'),
          Text(
            'Aucun numéro de carte, CVV, PIN Mobile Money ou OTP '
            'n’est stocké dans l’app Flutter. Les secrets restent côté serveur.',
            style: TextStyle(
              color: FunetColorRoles.secondaryText,
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(
          t.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: FunetColorRoles.secondaryText,
          ),
        ),
      );

  String _providerLabel(PaymentProvider p) {
    switch (p) {
      case PaymentProvider.mobileMoney:
        return 'Mobile Money';
      case PaymentProvider.mPesa:
        return 'M-Pesa';
      case PaymentProvider.orangeMoney:
        return 'Orange Money';
      case PaymentProvider.airtelMoney:
        return 'Airtel Money';
      case PaymentProvider.cardVisa:
        return 'Carte Visa';
      case PaymentProvider.cardMastercard:
        return 'Carte Mastercard';
      case PaymentProvider.sandbox:
        return 'Sandbox (test)';
    }
  }

  String _statusLabel(PaymentStatus s) {
    switch (s) {
      case PaymentStatus.pending:
        return 'En attente';
      case PaymentStatus.cancelled:
        return 'Annulé';
      case PaymentStatus.failed:
        return 'Échoué';
      case PaymentStatus.succeeded:
        return 'Réussi';
      default:
        return s.name;
    }
  }

  Future<void> _startPremiumCheckout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer le paiement'),
        content: Text(
          'Produit : ${PremiumCatalog.title}\n'
          'Prix : ${PremiumCatalog.price.display}\n'
          'Frais : 0.00 USD\n'
          'Total : ${PremiumCatalog.price.display}\n'
          'Renouvellement auto : ${_autoRenew ? 'oui' : 'non'}\n'
          'Moyen : ${_providerLabel(_provider)}\n\n'
          'Environnement sandbox — le paiement restera en attente '
          'jusqu’à un fournisseur réel.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final tx = await _payments.startCheckout(
      userId: MockData.currentUser.id,
      provider: _provider,
      productType: ProductType.premiumSubscription,
      amount: PremiumCatalog.price,
      autoRenew: _autoRenew,
      label: PremiumCatalog.title,
    );
    PremiumSubscriptionAuthority.instance.markPendingFromCheckout(
      userId: MockData.currentUser.id,
      transactionId: tx.id,
      autoRenew: _autoRenew,
    );
    // Refuse toute activation locale directe (sandbox).
    PremiumSubscriptionAuthority.instance
        .rejectClientOverride(MockData.currentUser.id);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Transaction ${tx.id} · statut pending (sandbox)',
        ),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () async {
            await _payments.cancel(tx.id);
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }
}

/// Paramètres mode de messagerie exclusif.
class FunetMessagingModePage extends StatefulWidget {
  const FunetMessagingModePage({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FunetMessagingModePage()),
    );
  }

  @override
  State<FunetMessagingModePage> createState() => _FunetMessagingModePageState();
}

class _FunetMessagingModePageState extends State<FunetMessagingModePage> {
  late MessagingSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings =
        LocalMessagingSettingsRepository.instance.get(MockData.currentUser.id);
  }

  Future<void> _setMode(MessagingPrivacyMode mode) async {
    if (_settings.mode == mode) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer de mode de messagerie ?'),
        content: Text(
          mode == MessagingPrivacyMode.public
              ? 'Messagerie publique : les personnes autorisées peuvent '
                  'envoyer une invitation visible dans Home → S’abonner → '
                  'Invitations (pas dans Chat).'
              : 'Messagerie sécurisée : seules les personnes correspondant '
                  'à vos contacts / numéro autorisé peuvent demander à écrire. '
                  'Le numéro n’est jamais affiché intégralement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final previous = _settings.mode;
    setState(() => _settings.setMode(mode));
    try {
      await LocalMessagingSettingsRepository.instance.save(_settings);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mode de messagerie enregistré')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _settings.setMode(previous));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Échec de l’enregistrement')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(title: const Text('Mode de messagerie')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Un seul mode actif à la fois',
            style: TextStyle(color: FunetColorRoles.secondaryText),
          ),
          const SizedBox(height: 12),
          RadioListTile<MessagingPrivacyMode>(
            value: MessagingPrivacyMode.public,
            groupValue: _settings.mode,
            onChanged: (v) => _setMode(v!),
            title: const Text('Messagerie publique'),
            subtitle: const Text(
              'Les personnes que vous ne connaissez pas peuvent vous envoyer '
              'une invitation de message.',
            ),
          ),
          RadioListTile<MessagingPrivacyMode>(
            value: MessagingPrivacyMode.secure,
            groupValue: _settings.mode,
            onChanged: (v) => _setMode(v!),
            title: const Text('Messagerie sécurisée'),
            subtitle: const Text(
              'Seuls les contacts ou utilisateurs autorisés peuvent commencer '
              'une conversation avec vous. Votre profil peut rester public.',
            ),
          ),
          const Divider(height: 32),
          Text(
            'Confidentialité du compte (indépendante)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          RadioListTile<AccountPrivacyMode>(
            value: AccountPrivacyMode.public,
            groupValue: _settings.accountPrivacy,
            onChanged: (v) async {
              setState(() => _settings.accountPrivacy = v!);
              await LocalMessagingSettingsRepository.instance.save(_settings);
            },
            title: const Text('Compte public'),
          ),
          RadioListTile<AccountPrivacyMode>(
            value: AccountPrivacyMode.private,
            groupValue: _settings.accountPrivacy,
            onChanged: (v) async {
              setState(() => _settings.accountPrivacy = v!);
              await LocalMessagingSettingsRepository.instance.save(_settings);
            },
            title: const Text('Compte privé'),
          ),
          const Divider(height: 32),
          SwitchListTile(
            title: const Text('Accusés de lecture'),
            value: _settings.readReceipts,
            onChanged: (v) async {
              setState(() => _settings.readReceipts = v);
              await LocalMessagingSettingsRepository.instance.save(_settings);
            },
          ),
          SwitchListTile(
            title: const Text('Indicateur de saisie'),
            value: _settings.typingIndicators,
            onChanged: (v) async {
              setState(() => _settings.typingIndicators = v);
              await LocalMessagingSettingsRepository.instance.save(_settings);
            },
          ),
          SwitchListTile(
            title: const Text('Messages vocaux'),
            value: _settings.voiceMessages,
            onChanged: (v) async {
              setState(() => _settings.voiceMessages = v);
              await LocalMessagingSettingsRepository.instance.save(_settings);
            },
          ),
        ],
      ),
    );
  }
}
