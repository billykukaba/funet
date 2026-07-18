import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Bouton « S'abonner » / « Abonné » — blanc / outline blanc.
class FunetFollowButton extends StatelessWidget {
  const FunetFollowButton({
    super.key,
    required this.following,
    required this.onPressed,
    this.expanded = false,
    this.compact = false,
  });

  final bool following;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;

  double get _height => compact ? 36.0 : 44.0;

  @override
  Widget build(BuildContext context) {
    final label = following ? 'Abonné' : "S'abonner";
    final child = FunetPressable(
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
          color: following ? Colors.transparent : Colors.white,
          borderRadius: FunetRadius.buttonBorder,
          border: following
              ? Border.all(color: Colors.white.withOpacity(0.9), width: 1.2)
              : null,
          boxShadow: following ? null : FunetShadows.whiteButton,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: following ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: compact ? 13 : 14,
            letterSpacing: 0.1,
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
          border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.2),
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
                color: Colors.white,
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
