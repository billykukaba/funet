import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';

/// Wordmark FUNET premium — élégant, sans halo agressif.
class FunetHomeLogo extends StatelessWidget {
  const FunetHomeLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final style = FunetTypography.brandWordmark().copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 1.6,
      shadows: reduce
          ? null
          : [
              Shadow(
                color: FunetColorRoles.activeIndicator.withOpacity(0.28),
                blurRadius: 12,
              ),
            ],
    );

    return Semantics(
      header: true,
      label: 'funet',
      child: Text('funet', style: style),
    );
  }
}
