import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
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
                  color: FunetColors.logoBlue.withOpacity(0.12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
                child: Center(
                  child: FunetIcon(
                    icon,
                    size: iconSize,
                    color: FunetColors.logoBlue.withOpacity(0.95),
                    weight: 500,
                  ),
                ),
              ),
              SizedBox(height: FunetSpacing.l),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: FunetSpacing.s),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.35,
                  color: Colors.white.withOpacity(0.55),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: FunetSpacing.l),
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
