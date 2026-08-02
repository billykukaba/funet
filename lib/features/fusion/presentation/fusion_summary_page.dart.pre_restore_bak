import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

/// Résumé de fin de Fusion — durée, participants, relancer.
class FusionSummaryPage extends StatelessWidget {
  const FusionSummaryPage({
    super.key,
    required this.mode,
    required this.participants,
    required this.duration,
  });

  final FusionMode mode;
  final List<String> participants;
  final Duration duration;

  static void open(
    BuildContext context, {
    required FusionMode mode,
    required List<String> participants,
    required Duration duration,
  }) {
    openFunetFullscreen(
      context,
      FusionSummaryPage(
        mode: mode,
        participants: participants,
        duration: duration,
      ),
    );
  }

  String get _durationLabel {
    final m = duration.inMinutes;
    final s = duration.inSeconds % 60;
    if (m <= 0) return '$s s';
    return '$m min ${s.toString().padLeft(2, '0')} s';
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: 'Fusion terminée',
      subtitle: 'Résumé de la session',
      onBack: () => FunetBackNavigation.pop(context),
      body: ListView(
        padding: const EdgeInsets.all(FunetSpacing.l),
        children: [
          FunetCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Durée', style: FunetTypography.labelSmall()),
                const SizedBox(height: 4),
                Text(_durationLabel, style: FunetTypography.titleLarge()),
                const SizedBox(height: FunetSpacing.m),
                Text(
                  mode == FusionMode.video ? 'Mode vidéo' : 'Mode vocal',
                  style: FunetTypography.bodySmall(),
                ),
                const SizedBox(height: 4),
                Text(
                  '${participants.length} participant'
                  '${participants.length > 1 ? 's' : ''}',
                  style: FunetTypography.bodyMedium(),
                ),
              ],
            ),
          ),
          const SizedBox(height: FunetSpacing.l),
          Text('Participants', style: FunetTypography.titleSmall()),
          const SizedBox(height: FunetSpacing.s),
          for (var i = 0; i < participants.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundImage: NetworkImage(
                  'https://picsum.photos/seed/fusion-sum-${participants[i]}/200',
                ),
              ),
              title: Text(participants[i]),
              subtitle: i == 0 ? const Text('Organisateur') : null,
              trailing: i == 0
                  ? FunetIcon(
                      FunetSymbols.star,
                      color: FunetColorRoles.activeIndicator,
                      size: 18,
                    )
                  : null,
            ),
          const SizedBox(height: FunetSpacing.xl),
          FunetButton(
            label: 'Relancer une Fusion',
            icon: const FunetIcon(FunetSymbols.fusion, size: 20),
            expanded: true,
            onPressed: () {
              FunetBackNavigation.pop(context);
              FusionSetupPage.open(context);
            },
          ),
          const SizedBox(height: FunetSpacing.s),
          FunetButton(
            label: 'Retour',
            variant: FunetButtonVariant.outline,
            expanded: true,
            onPressed: () => FunetBackNavigation.pop(context),
          ),
        ],
      ),
    );
  }
}
