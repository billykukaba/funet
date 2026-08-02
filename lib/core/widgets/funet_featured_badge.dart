import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';

/// Badge discret pour contenu réellement mis en avant (Premium).
class FunetFeaturedBadge extends StatelessWidget {
  const FunetFeaturedBadge({
    super.key,
    this.label = 'Mis en avant',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FunetSemanticIconColors.premium.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: FunetSemanticIconColors.premium,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
