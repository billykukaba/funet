import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Ligne d’action premium — remplace progressivement [ListTile] dans menus/sheets.
class FunetActionTile extends StatelessWidget {
  const FunetActionTile({
    super.key,
    required this.label,
    this.subtitle,
    this.leading,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.enabled = true,
  });

  final String label;
  final String? subtitle;
  final Widget? leading;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final fg = destructive
        ? FunetColorRoles.destructiveAction
        : FunetColorRoles.textPrimary;
    final iconColor = destructive
        ? FunetColorRoles.destructiveAction
        : FunetColorRoles.neutralIcon;

    return Semantics(
      button: onTap != null,
      enabled: enabled && onTap != null,
      label: label,
      child: FunetPressable(
        onTap: enabled ? onTap : null,
        enabled: enabled && onTap != null,
        scale: FunetMotion.microPressScale,
        borderRadius: BorderRadius.circular(FunetRadius.m),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FunetSpacing.m,
            vertical: 12,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: FunetSpacing.m),
              ] else if (icon != null) ...[
                FunetIcon(icon!, size: 22, color: iconColor),
                const SizedBox(width: FunetSpacing.m),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.titleSmall(color: fg).copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FunetTypography.bodySmall(
                          color: FunetColorRoles.tertiaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                FunetIcon(
                  FunetSymbols.chevronRight,
                  size: 18,
                  color: FunetColorRoles.tertiaryText,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entrée menu popup FUNET (à utiliser dans [FunetPopupMenu] / [PopupMenuButton]).
PopupMenuItem<T> funetPopupItem<T>({
  required T value,
  required String label,
  IconData? icon,
  bool destructive = false,
  bool enabled = true,
}) {
  final fg = destructive
      ? FunetColorRoles.destructiveAction
      : FunetColorRoles.textPrimary;
  final ic = destructive
      ? FunetColorRoles.destructiveAction
      : FunetColorRoles.neutralIcon;
  return PopupMenuItem<T>(
    value: value,
    enabled: enabled,
    height: 44,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Row(
      children: [
        if (icon != null) ...[
          FunetIcon(icon, size: 20, color: ic),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            label,
            style: FunetTypography.bodyMedium(color: fg).copyWith(
              fontWeight: FontWeight.w500,
              fontSize: 14.5,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Surface menu flottante — décoration partagée.
BoxDecoration funetMenuDecoration() {
  return BoxDecoration(
    color: FunetColorRoles.surfaceElevated,
    borderRadius: BorderRadius.circular(FunetRadius.m),
    border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
    boxShadow: FunetShadows.floating,
  );
}
