import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Panneau informatif « Réactions 3D / OMNI ».
///
/// Aucune génération 3D, aucun maillage, aucun asset fabriqué ici —
/// ouverture depuis [FunetEmojiPanel] uniquement.
class OmniAvatarMediaSheet extends StatelessWidget {
  const OmniAvatarMediaSheet({super.key});

  /// Ouvre le bottom sheet informatif (appelé par le chip « Réactions 3D »).
  static void open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColors.background,
      builder: (context) => const OmniAvatarMediaSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Réactions OMNI',
                  style: TextStyle(
                    color: FunetColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Fermer',
                onPressed: () => FunetBackNavigation.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: FunetColors.textPrimary,
                ),
              ),
            ],
          ),
          const Text(
            'Un avatar vivant est un asset 3D. Une vidéo est un rendu. '
            'Un GIF est un export. Aucun maillage n\'est généré ici.',
            style: TextStyle(color: FunetColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Text(
            'Mode statique et mode animé restent séparés de la vidéo.',
            style: TextStyle(color: FunetColors.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Une photo maître exige un consentement et reste isolée '
            'à son propriétaire.',
            style: TextStyle(color: FunetColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
