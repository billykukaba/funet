import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Présentation commune icône + label de la barre de navigation.
///
/// Actif   → bleu FUNET (couleur / fill du glyph)
/// Inactif → neutre atténué
///
/// Pas de barre sous l’icône. Même conteneur actif / inactif.
class FunetNavigationItemVisual extends StatelessWidget {
  const FunetNavigationItemVisual({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
  });

  final Widget icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? FunetColors.primary : FunetColorRoles.inactiveIconColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: FunetIconTokens.navIconBox,
          width: FunetIconTokens.navIconBox,
          child: Center(child: icon),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            height: 1.0,
            letterSpacing: -0.05,
          ),
        ),
      ],
    );
  }
}
