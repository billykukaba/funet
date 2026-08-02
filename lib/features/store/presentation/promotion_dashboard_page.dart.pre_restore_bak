import 'package:flutter/material.dart';
import 'package:funet/core/commerce/commerce_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';

/// Visibilité Premium — information uniquement.
///
/// Aucun achat de vues / likes / abonnés. Le seul produit payant reste
/// [PremiumCatalog] (10 USD).
class PromotionDashboardPage extends StatelessWidget {
  const PromotionDashboardPage({super.key});

  static void open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PromotionDashboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(title: const Text('Visibilité Premium')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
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
                Row(
                  children: [
                    FunetIcon(
                      FunetSymbols.workspacePremium,
                      color: FunetColorRoles.premiumState,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Découverte équitable',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'FUNET Premium peut améliorer la fréquence d’apparition '
                  'dans Explore et la probabilité d’être recommandé. '
                  'Cela n’ajoute jamais de fausses vues, likes, commentaires '
                  'ou abonnés.',
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Bonus de découverte max. : ~18 % '
                  '(modéré et transparent). '
                  'Le classement reste équitable — Premium ne garantit '
                  'pas la première place.',
                  style: TextStyle(
                    color: FunetColorRoles.tertiaryText,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoRow(
            icon: FunetSymbols.check,
            text: 'Interactions affichées = actions réelles',
          ),
          _InfoRow(
            icon: FunetSymbols.close,
            text: 'Aucun pack de vues, likes ou abonnés',
          ),
          _InfoRow(
            icon: FunetSymbols.close,
            text: 'Aucune promotion séparée payante',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => FunetPaymentsHubPage.open(context),
            icon: const FunetIcon(FunetSymbols.workspacePremium, size: 18),
            label: Text(
              'Voir Premium — ${PremiumCatalog.price.display}',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FunetIcon(icon, size: 18, color: FunetColorRoles.secondaryText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: FunetColorRoles.secondaryText,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
