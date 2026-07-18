import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Bandeau « N nouvelles tendances » + Actualiser (sans jump scroll).
class TendanceRefreshBanner extends StatelessWidget {
  const TendanceRefreshBanner({
    super.key,
    required this.count,
    required this.onRefresh,
    this.onDismiss,
  });

  final int count;
  final VoidCallback onRefresh;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        FunetSpacing.s,
        FunetSpacing.l,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurfaceStrong,
          borderRadius: BorderRadius.circular(FunetRadius.s),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Row(
          children: [
            FunetIcon(
              FunetSymbols.autorenew,
              size: 18,
              color: FunetColorRoles.neutralIcon,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count nouvelles tendances',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            FunetPressable(
              onTap: onRefresh,
              scale: 0.96,
              child: const Text(
                'Actualiser',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: FunetColorRoles.onSurface,
                ),
              ),
            ),
            if (onDismiss != null) ...[
              const SizedBox(width: 4),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: onDismiss,
                icon: FunetIcon(
                  FunetSymbols.close,
                  size: 16,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
