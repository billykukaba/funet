import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_card.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

/// Résumé de fin de Fusion — durée, participants, résumé Jarvis (consentement).
class FusionSummaryPage extends StatefulWidget {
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

  @override
  State<FusionSummaryPage> createState() => _FusionSummaryPageState();
}

class _FusionSummaryPageState extends State<FusionSummaryPage> {
  bool _consentPersist = false;
  bool _loading = false;
  JarvisFusionAssistResponse? _assist;

  String get _durationLabel {
    final m = widget.duration.inMinutes;
    final s = widget.duration.inSeconds % 60;
    if (m <= 0) return '$s s';
    return '$m min ${s.toString().padLeft(2, '0')} s';
  }

  List<Map<String, dynamic>> get _participantPayload => [
        for (var i = 0; i < widget.participants.length; i++)
          {
            'displayName': widget.participants[i],
            'role': i == 0 ? 'host' : 'participant',
          },
      ];

  Future<void> _loadJarvisSummary() async {
    setState(() => _loading = true);
    final response = await JarvisClient().fusionSummary(
      userId: MockData.currentUser.id,
      mode: widget.mode == FusionMode.video ? 'video' : 'audio',
      participants: _participantPayload,
      durationSeconds: widget.duration.inSeconds,
      consentPersist: _consentPersist,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _assist = response;
    });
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
                  widget.mode == FusionMode.video
                      ? 'Mode vidéo'
                      : 'Mode vocal',
                  style: FunetTypography.bodySmall(),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.participants.length} participant'
                  '${widget.participants.length > 1 ? 's' : ''}',
                  style: FunetTypography.bodyMedium(),
                ),
              ],
            ),
          ),
          const SizedBox(height: FunetSpacing.l),
          Text('Participants', style: FunetTypography.titleSmall()),
          const SizedBox(height: FunetSpacing.s),
          for (var i = 0; i < widget.participants.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundImage: NetworkImage(
                  'https://picsum.photos/seed/fusion-sum-${widget.participants[i]}/200',
                ),
              ),
              title: Text(widget.participants[i]),
              subtitle: i == 0 ? const Text('Organisateur') : null,
              trailing: i == 0
                  ? FunetIcon(
                      FunetSymbols.star,
                      color: FunetColorRoles.activeIndicator,
                      size: 18,
                    )
                  : null,
            ),
          const SizedBox(height: FunetSpacing.l),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Conserver le résumé Jarvis'),
            subtitle: const Text(
              'Désactivé par défaut — confidentialité Fusion',
            ),
            value: _consentPersist,
            onChanged: (v) => setState(() => _consentPersist = v),
          ),
          FunetButton(
            label: _loading ? 'Chargement…' : 'Résumé Jarvis',
            icon: const FunetIcon(FunetSymbols.graphicEq, size: 20),
            expanded: true,
            onPressed: _loading ? null : _loadJarvisSummary,
          ),
          if (_loading) ...[
            const SizedBox(height: FunetSpacing.m),
            const Center(child: FunetLoader()),
          ],
          if (_assist != null) ...[
            const SizedBox(height: FunetSpacing.m),
            FunetCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_assist!.message, style: FunetTypography.bodySmall()),
                  if (_assist!.summary != null) ...[
                    const SizedBox(height: 8),
                    Text(_assist!.summary!, style: FunetTypography.bodyMedium()),
                  ],
                  if (_assist!.ephemeral)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Éphémère — non stocké sans consentement.',
                        style: TextStyle(
                          fontSize: 12,
                          color: FunetColorRoles.tertiaryText,
                        ),
                      ),
                    ),
                ],
              ),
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
