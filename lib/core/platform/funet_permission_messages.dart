import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Messages utilisateur pour permissions refusées (Web + Android).
abstract final class FunetPermissionMessages {
  static const micDenied =
      'Micro refusé. Autorise le microphone dans les réglages pour continuer.';
  static const galleryDenied =
      'Accès photos refusé. Autorise la galerie pour envoyer des images.';
  static const cameraDenied =
      'Caméra refusée. Autorise la caméra dans les réglages.';
  static const notificationDenied =
      'Notifications refusées. Tu peux les activer plus tard dans les réglages.';

  static void showDenied(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: FunetColorRoles.neutralSurfaceStrong,
      ),
    );
  }
}
