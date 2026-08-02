import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/vision/funet_studio_pro.dart';
import 'package:funet/core/widgets/funet_card.dart';

/// Entrée Studio Pro dans « Moi » — architecture / aperçu (modules non actifs).
class FunetStudioProTeaser extends StatelessWidget {
  const FunetStudioProTeaser({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
      child: FunetCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FunetIcon(
                  FunetSymbols.workspacePremium,
                  size: 20,
                  color: FunetColorRoles.premiumState,
                  filled: true,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Studio Pro',
                    style: FunetTypography.titleSmall(),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FunetSurfaces.translucent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: FunetSurfaces.hairline),
                  ),
                  child: Text(
                    'Bientôt',
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.tertiaryText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Espace créateur premium — analytique, planification et brand kit.',
              style: FunetTypography.bodySmall(
                color: FunetColorRoles.secondaryText,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in FunetStudioProCatalog.modules.take(4))
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(m.title, style: FunetTypography.labelSmall()),
                    backgroundColor: FunetSurfaces.translucent,
                    side: BorderSide(color: FunetSurfaces.hairline),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
