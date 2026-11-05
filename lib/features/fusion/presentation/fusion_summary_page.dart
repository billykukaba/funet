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
import 'package:funet/features/fusion/domain/fusion_recap_view_data.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

/// Résumé de fin de Fusion — affiche les structures OMNI (Recap) si fournies.
class FusionSummaryPage extends StatelessWidget {
  const FusionSummaryPage({
    super.key,
    required this.mode,
    required this.participants,
    required this.duration,
    this.recap,
  });

  final FusionMode mode;
  final List<String> participants;
  final Duration duration;
  final FusionRecapViewData? recap;

  static void open(
    BuildContext context, {
    required FusionMode mode,
    required List<String> participants,
    required Duration duration,
    FusionRecapViewData? recap,
  }) {
    openFunetFullscreen(
      context,
      FusionSummaryPage(
        mode: mode,
        participants: participants,
        duration: duration,
        recap: recap,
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
    final data = recap;
    final names = data != null && data.participants.isNotEmpty
        ? data.participants
        : participants;

    return FunetFullscreenScaffold(
      title: data?.title ?? 'Fusion terminée',
      subtitle: data?.message.isNotEmpty == true
          ? data!.message
          : 'Résumé de la session',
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
                Text(
                  data?.durationLabel ?? _durationLabel,
                  style: FunetTypography.titleLarge(),
                ),
                const SizedBox(height: FunetSpacing.m),
                Text(
                  mode == FusionMode.video ? 'Mode vidéo' : 'Mode vocal',
                  style: FunetTypography.bodySmall(),
                ),
                const SizedBox(height: 4),
                Text(
                  '${names.length} participant${names.length > 1 ? 's' : ''}',
                  style: FunetTypography.bodyMedium(),
                ),
                if (data != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Niveau: ${data.level}',
                    style: FunetTypography.labelSmall(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: FunetSpacing.l),
          Text('Participants', style: FunetTypography.titleSmall()),
          const SizedBox(height: FunetSpacing.s),
          for (var i = 0; i < names.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundImage: NetworkImage(
                  'https://picsum.photos/seed/fusion-sum-${names[i]}/200',
                ),
              ),
              title: Text(names[i]),
              subtitle: i == 0 ? const Text('Organisateur') : null,
              trailing: i == 0
                  ? FunetIcon(
                      FunetSymbols.star,
                      color: FunetColorRoles.activeIndicator,
                      size: 18,
                    )
                  : null,
            ),
          if (data != null && data.subjects.isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.l),
            Text('Sujets', style: FunetTypography.titleSmall()),
            const SizedBox(height: FunetSpacing.s),
            for (final s in data.subjects)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s),
              ),
          ],
          if (data != null && data.decisions.isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.l),
            Text('Décisions', style: FunetTypography.titleSmall()),
            const SizedBox(height: FunetSpacing.s),
            for (final d in data.decisions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const FunetIcon(FunetSymbols.check, size: 18),
                title: Text(d),
              ),
          ],
          if (data != null && data.tasks.isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.l),
            Text('Tâches', style: FunetTypography.titleSmall()),
            const SizedBox(height: FunetSpacing.s),
            for (final t in data.tasks)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.text),
                subtitle: Text(
                  [
                    if (t.assignee != null) 'Resp. ${t.assignee}',
                    if (t.due != null) 'Échéance ${t.due}',
                    if (t.ambiguous) 'Responsable à clarifier',
                  ].join(' · '),
                ),
              ),
          ],
          if (data != null && data.questions.isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.l),
            Text('Questions ouvertes', style: FunetTypography.titleSmall()),
            const SizedBox(height: FunetSpacing.s),
            for (final q in data.questions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(q),
              ),
          ],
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
