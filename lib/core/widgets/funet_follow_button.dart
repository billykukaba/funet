import 'package:flutter/material.dart';
import 'package:funet/core/social/funet_social_relation_kind.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

export 'package:funet/core/social/funet_social_relation_kind.dart'
    show FunetSocialRelationKind, FunetFollowLabels;

/// Bouton relation sociale — libellés selon [relationKind].
///
/// Défaut : compte personnel ([FunetSocialRelationKind.personalFollow]).
class FunetFollowButton extends StatelessWidget {
  const FunetFollowButton({
    super.key,
    required this.following,
    required this.onPressed,
    this.relationKind = FunetSocialRelationKind.personalFollow,
    this.expanded = false,
    this.compact = false,
  });

  final bool following;
  final VoidCallback? onPressed;

  /// Type de relation — [channelSubscribe] uniquement sur une identité Chaîne.
  final FunetSocialRelationKind relationKind;

  final bool expanded;
  final bool compact;

  double get _height => compact ? 36.0 : 44.0;

  @override
  Widget build(BuildContext context) {
    final label =
        FunetFollowLabels.action(relationKind, active: following);
    final semantics =
        FunetFollowLabels.semantics(relationKind, active: following);
    final child = Semantics(
      button: true,
      label: semantics,
      child: FunetPressable(
        onTap: onPressed,
        enabled: onPressed != null,
        scale: 0.97,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: _height,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? FunetSpacing.m : FunetSpacing.l,
          ),
          decoration: BoxDecoration(
            color: following
                ? Colors.transparent
                : FunetColorRoles.secondaryAction,
            borderRadius: FunetRadius.buttonBorder,
            border: following
                ? Border.all(
                    color: FunetColorRoles.secondaryOutline,
                    width: 1.2,
                  )
                : null,
            boxShadow: following ? null : FunetShadows.whiteButton,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (following) ...[
                Icon(
                  Icons.check_rounded,
                  size: compact ? 16 : 18,
                  color: FunetColorRoles.textPrimary,
                ),
                SizedBox(width: compact ? 4 : 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: following
                        ? FunetColorRoles.textPrimary
                        : FunetColorRoles.onSecondaryAction,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 13 : 14,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: child);
    }
    return child;
  }
}

/// Bouton Message — outline blanc, paire visuelle avec [FunetFollowButton].
class FunetMessageButton extends StatelessWidget {
  const FunetMessageButton({
    super.key,
    required this.onPressed,
    this.expanded = false,
    this.compact = false,
    this.icon,
  });

  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;
  final Widget? icon;

  double get _height => compact ? 36.0 : 44.0;

  @override
  Widget build(BuildContext context) {
    final child = FunetPressable(
      onTap: onPressed,
      enabled: onPressed != null,
      scale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: _height,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? FunetSpacing.m : FunetSpacing.l,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: FunetRadius.buttonBorder,
          border: Border.all(
            color: FunetColorRoles.secondaryOutline,
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: FunetSpacing.s),
            ],
            Text(
              'Message',
              style: TextStyle(
                color: FunetColorRoles.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: compact ? 13 : 14,
              ),
            ),
          ],
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: child);
    }
    return child;
  }
}
