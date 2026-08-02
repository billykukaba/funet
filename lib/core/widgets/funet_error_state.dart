import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';

/// État d’erreur / serveur indisponible / hors ligne.
class FunetErrorState extends StatelessWidget {
  const FunetErrorState({
    super.key,
    this.title = 'Une erreur est survenue',
    this.message = 'Réessaie dans un instant.',
    this.actionLabel = 'Réessayer',
    this.onRetry,
    this.compact = false,
    this.icon = FunetSymbols.settings,
  });

  const FunetErrorState.unavailable({
    super.key,
    this.onRetry,
    this.compact = false,
  })  : title = 'Service indisponible',
        message = 'Jarvis ou le serveur FUNET est momentanément indisponible.',
        actionLabel = 'Réessayer',
        icon = FunetSymbols.cloudOff;

  const FunetErrorState.offline({
    super.key,
    this.onRetry,
    this.compact = false,
  })  : title = 'Hors ligne',
        message = 'Vérifie ta connexion internet.',
        actionLabel = 'Réessayer',
        icon = FunetSymbols.wifiOff;

  const FunetErrorState.connectionLost({
    super.key,
    this.onRetry,
    this.compact = false,
  })  : title = 'Connexion perdue',
        message = 'La liaison avec FUNET a été interrompue.',
        actionLabel = 'Reconnecter',
        icon = FunetSymbols.wifiOff;

  const FunetErrorState.reconnecting({
    super.key,
    this.onRetry,
    this.compact = false,
  })  : title = 'Reconnexion…',
        message = 'Rétablissement de la connexion en cours.',
        actionLabel = null,
        icon = FunetSymbols.autorenew;

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onRetry;
  final bool compact;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return FunetEmptyState(
      title: title,
      message: message,
      icon: icon,
      actionLabel: onRetry == null ? null : actionLabel,
      onAction: onRetry,
      compact: compact,
    );
  }
}

/// Alias bouton réessayer.
class FunetRetryButton extends StatelessWidget {
  const FunetRetryButton({
    super.key,
    required this.onPressed,
    this.label = 'Réessayer',
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FunetButton(
      label: label,
      onPressed: onPressed,
      variant: FunetButtonVariant.outline,
      compact: true,
    );
  }
}
