import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';

/// Bandeau qualité / sécurité discret (mock flags).
class TendanceQualityBanner extends StatelessWidget {
  const TendanceQualityBanner({super.key, required this.topic});

  final TendanceTopic topic;

  @override
  Widget build(BuildContext context) {
    if (!topic.isSensitive && !topic.isUnverified) {
      return const SizedBox.shrink();
    }

    final parts = <String>[];
    if (topic.isSensitive) parts.add('sujet sensible');
    if (topic.isUnverified) parts.add('contenu peu vérifié');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        FunetSpacing.l,
        FunetSpacing.s,
        FunetSpacing.l,
        0,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: FunetColorRoles.warningState.withOpacity(0.12),
        borderRadius: BorderRadius.circular(FunetRadius.s),
        border: Border.all(
          color: FunetColorRoles.warningState.withOpacity(0.28),
        ),
      ),
      child: Row(
        children: [
          const FunetIcon(
            FunetSymbols.shield,
            size: 18,
            color: FunetColorRoles.warningState,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Avertissement : ${parts.join(' · ')}. Vérifie les sources.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.3,
                color: FunetColorRoles.onSurface.withOpacity(0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
