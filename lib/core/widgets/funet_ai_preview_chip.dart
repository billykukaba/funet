import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Chip commun « Aperçu IA » — Home · Flow · Tendances / Découvrir · statuts.
///
/// NE PAS dupliquer (HomeApercuIA / FlowApercuIA / TendanceApercuIA).
class FunetAiPreviewChip extends StatelessWidget {
  const FunetAiPreviewChip({
    super.key,
    required this.onTap,
    this.label = 'Aperçu IA',
  });

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: FunetColors.funetBlueSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: FunetColors.funetBlue.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FunetIcon(
                FunetSymbols.autoAwesome,
                size: 16,
                color: FunetColors.funetBlue,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: FunetColorRoles.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
