import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';

/// État vide moderne FUNET (icône + titre + message + action optionnelle).
class FunetEmptyState extends StatelessWidget {
  const FunetEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = FunetSymbols.autoAwesome,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  const FunetEmptyState.search({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun résultat',
        message = 'Aucun utilisateur ne correspond à ta recherche.',
        icon = FunetSymbols.search;

  const FunetEmptyState.followers({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun abonnement',
        message = 'Tes abonnements et suggestions apparaîtront ici.',
        icon = FunetSymbols.people;

  const FunetEmptyState.notifications({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucune notification',
        message = 'Tes alertes FUNET s’afficheront ici.',
        icon = FunetSymbols.notifications;

  const FunetEmptyState.live({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun Live',
        message = 'Aucun live n’est disponible pour le moment.',
        icon = FunetSymbols.live;

  const FunetEmptyState.participants({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun participant',
        message = 'Invite des contacts pour démarrer une Fusion.',
        icon = FunetSymbols.groups;

  const FunetEmptyState.favorites({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun favori',
        message = 'Tes Discovert favoris apparaîtront ici.',
        icon = FunetSymbols.bookmark;

  const FunetEmptyState.publications({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucune publication',
        message = 'Les nouvelles publications apparaîtront ici.',
        icon = FunetSymbols.gridView;

  const FunetEmptyState.messages({
    super.key,
    this.onAction,
    this.actionLabel = 'Nouvelle conversation',
    this.compact = false,
  })  : title = 'Aucun message',
        message = 'Commence une conversation avec un utilisateur FUNET.',
        icon = FunetSymbols.forum;

  const FunetEmptyState.online({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Personne en ligne',
        message = 'Tes contacts en ligne apparaîtront ici.',
        icon = FunetSymbols.sensors;

  const FunetEmptyState.ranking({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucun classement',
        message = 'Les classements FUNET apparaîtront ici.',
        icon = FunetSymbols.leaderboard;

  const FunetEmptyState.alerts({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Aucune alerte',
        message = 'Tes alertes FUNET s’afficheront ici.',
        icon = FunetSymbols.notifications;

  const FunetEmptyState.deleted({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Contenu supprimé',
        message = 'Ce contenu n’est plus disponible.',
        icon = FunetSymbols.visibilityOff;

  const FunetEmptyState.userNotFound({
    super.key,
    this.onAction,
    this.actionLabel,
    this.compact = false,
  })  : title = 'Utilisateur introuvable',
        message = 'Ce profil n’existe pas ou n’est plus accessible.',
        icon = FunetSymbols.person;

  const FunetEmptyState.permissionDenied({
    super.key,
    this.onAction,
    this.actionLabel = 'Ouvrir les réglages',
    this.compact = false,
  })  : title = 'Permission refusée',
        message = 'Autorise l’accès pour continuer (micro, caméra, photos…).',
        icon = FunetSymbols.adminPanel;

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final iconSize = compact ? 36.0 : 48.0;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: FunetSpacing.xl,
          vertical: compact ? FunetSpacing.l : FunetSpacing.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconSize + 28,
                height: iconSize + 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: FunetColorRoles.neutralSurface,
                  border: Border.all(
                    color: FunetColorRoles.neutralBorderSubtle,
                  ),
                ),
                child: Center(
                  child: FunetIcon(
                    icon,
                    size: iconSize,
                    color: FunetColorRoles.neutralIcon,
                    weight: 500,
                  ),
                ),
              ),
              const SizedBox(height: FunetSpacing.l),
              Text(
                title,
                textAlign: TextAlign.center,
                style: FunetTypography.titleMedium(),
              ),
              const SizedBox(height: FunetSpacing.s),
              Text(
                message,
                textAlign: TextAlign.center,
                style: FunetTypography.bodySmall(),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: FunetSpacing.l),
                FunetButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: FunetButtonVariant.outline,
                  compact: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
