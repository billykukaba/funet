import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_haptics.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

enum FunetButtonVariant {
  /// Bleu FUNET — une seule action principale par vue.
  primary,

  /// Fond blanc, texte noir.
  secondary,

  /// Transparent + bordure neutre.
  outline,

  /// Transparent, texte neutre, sans bordure.
  tertiary,

  /// Alias ghost = tertiary.
  ghost,
  danger,
  compact,
  icon,
}

/// Bouton FUNET unifié.
/// [primary] = seul variant bleu (confirmation). Les autres restent neutres.
class FunetButton extends StatelessWidget {
  const FunetButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = FunetButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = false,
    this.compact = false,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final FunetButtonVariant variant;
  final Widget? icon;
  final bool loading;
  final bool expanded;
  final bool compact;
  final double? height;

  double get _height {
    if (height != null) return height!;
    if (variant == FunetButtonVariant.compact || compact) return 40;
    if (variant == FunetButtonVariant.icon) return 44;
    return 48;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final h = _height;

    late final Color bg;
    late final Color fg;
    Border? border;
    List<BoxShadow>? shadows;

    switch (variant) {
      case FunetButtonVariant.primary:
        bg = FunetColorRoles.primaryAction;
        fg = FunetColorRoles.onPrimaryAction;
        shadows = FunetShadows.soft;
      case FunetButtonVariant.secondary:
        bg = FunetColorRoles.secondaryAction;
        fg = FunetColorRoles.onSecondaryAction;
        shadows = FunetShadows.whiteButton;
      case FunetButtonVariant.outline:
        bg = Colors.transparent;
        fg = FunetColorRoles.onSurface;
        border =
            Border.all(color: FunetColorRoles.secondaryOutline, width: 1.2);
      case FunetButtonVariant.tertiary:
      case FunetButtonVariant.ghost:
        bg = FunetColorRoles.tertiaryAction;
        fg = FunetColorRoles.onTertiaryAction;
      case FunetButtonVariant.danger:
        bg = FunetColorRoles.destructiveAction;
        fg = FunetColorRoles.onDestructiveAction;
        shadows = FunetShadows.soft;
      case FunetButtonVariant.compact:
        bg = FunetColorRoles.neutralSurfaceStrong;
        fg = FunetColorRoles.onSurface;
      case FunetButtonVariant.icon:
        bg = FunetColorRoles.neutralSurface;
        fg = FunetColorRoles.onSurface;
    }

    final child = loading
        ? FunetLoader.compact(color: fg)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: FunetSpacing.s),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg.withOpacity(enabled ? 1 : 0.45),
                    fontWeight: FontWeight.w600,
                    fontSize: compact || variant == FunetButtonVariant.compact
                        ? 13.5
                        : 15,
                  ),
                ),
              ),
            ],
          );

    final button = FunetPressable(
      onTap: enabled
          ? () {
              if (variant == FunetButtonVariant.primary ||
                  variant == FunetButtonVariant.danger) {
                FunetHaptics.light();
              }
              onPressed!();
            }
          : null,
      enabled: enabled,
      scale: 0.97,
      child: AnimatedContainer(
        duration: FunetMotion.duration(context, FunetMotion.fast),
        curve: FunetMotion.curve(context),
        height: h,
        padding: EdgeInsets.symmetric(
          horizontal: variant == FunetButtonVariant.icon
              ? FunetSpacing.m
              : FunetSpacing.l,
        ),
        decoration: BoxDecoration(
          color: enabled ? bg : bg.withOpacity(0.45),
          borderRadius: FunetRadius.buttonBorder,
          border: border,
          boxShadow: enabled ? shadows : null,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
