import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';

/// Séparateur premium FUNET — ligne fine réellement visible.
class FunetHairline extends StatelessWidget {
  const FunetHairline({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.height = 1.15,
    this.accent,
  });

  final EdgeInsetsGeometry padding;
  final double height;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Container(
        height: height,
        decoration: FunetSurfaces.hairlineGradient(accent: accent),
      ),
    );
  }
}

/// Titre de section premium (ex. « Statuts », « Tendance »).
class FunetSectionHeader extends StatelessWidget {
  const FunetSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final compact = FunetBreakpoints.isPhone(context);
    return Padding(
      padding: padding ??
          EdgeInsets.fromLTRB(
            FunetBreakpoints.pageHorizontalPadding(context),
            compact ? 6 : 8,
            FunetBreakpoints.pageHorizontalPadding(context),
            FunetSpacing.s,
          ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FunetTypography.titleSmall(
                    color: FunetColorRoles.textPrimary.withOpacity(0.94),
                  ).copyWith(
                    letterSpacing: 0.35,
                    fontSize: compact ? 15 : 16,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: FunetTypography.labelSmall(),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Conteneur de page avec largeur max confortable (Web).
class FunetContentFrame extends StatelessWidget {
  const FunetContentFrame({
    super.key,
    required this.child,
    this.maxWidth = FunetBreakpoints.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
