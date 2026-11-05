import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/features/fusion/domain/fusion_communication.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';

Future<void> showFusionCommunicationPanel({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return AnimatedBuilder(
            animation: session,
            builder: (context, _) {
              return SafeArea(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: FunetColorRoles.neutralBorderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Communication',
                      style: FunetTypography.titleMedium(),
                    ),
                    Text(
                      'Room · ${session.viewingRoom.name}',
                      style: FunetTypography.labelSmall(),
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle('Sous-titres'),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Live Captions'),
                      subtitle: Text(session.captionState.labelFr),
                      value: session.captionsActive,
                      onChanged: (v) {
                        session.setCaptionsEnabled(v);
                        onChanged();
                      },
                    ),
                    if (session.captionsActive) ...[
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () {
                              session.setCaptionServiceState(
                                FusionCaptionServiceState.paused,
                              );
                              onChanged();
                            },
                            child: const Text('Pause'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              session.setCaptionServiceState(
                                FusionCaptionServiceState.active,
                              );
                              onChanged();
                            },
                            child: const Text('Reprendre'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              session.setCaptionServiceState(
                                FusionCaptionServiceState.error,
                              );
                              onChanged();
                            },
                            child: const Text('Simuler erreur'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              session.setCaptionServiceState(
                                FusionCaptionServiceState.reconnecting,
                              );
                              onChanged();
                              Future<void>.delayed(
                                const Duration(seconds: 1),
                                () {
                                  session.setCaptionServiceState(
                                    FusionCaptionServiceState.active,
                                  );
                                  onChanged();
                                },
                              );
                            },
                            child: const Text('Reconnexion'),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Afficher le locuteur'),
                        value: session.showSpeakerInCaptions,
                        onChanged: (v) {
                          session.setShowSpeakerInCaptions(v);
                          onChanged();
                        },
                      ),
                      Text('Taille du texte', style: FunetTypography.labelSmall()),
                      Slider(
                        value: session.captionTextScale,
                        min: 0.9,
                        max: 1.4,
                        divisions: 5,
                        label: session.captionTextScale.toStringAsFixed(1),
                        onChanged: (v) {
                          session.setCaptionTextScale(v);
                          onChanged();
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    _sectionTitle('Traduction'),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Traduction en direct'),
                      subtitle: Text(
                        '${session.translationState.labelFr}'
                        '${session.translationActive ? ' · Traduit automatiquement' : ''}',
                      ),
                      value: session.translationActive,
                      onChanged: (v) {
                        session.setTranslationEnabled(v);
                        onChanged();
                      },
                    ),
                    Text(
                      'Langue de compréhension (personnelle)',
                      style: FunetTypography.labelSmall(),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final lang in FusionLanguageOption.supported)
                          ChoiceChip(
                            label: Text(lang.label),
                            selected:
                                session.preferredLanguageCode == lang.code,
                            onSelected: (_) {
                              session.setPreferredLanguage(lang.code);
                              onChanged();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Affichage', style: FunetTypography.labelSmall()),
                    SegmentedButton<FusionCaptionDisplayMode>(
                      segments: const [
                        ButtonSegment(
                          value: FusionCaptionDisplayMode.original,
                          label: Text('Original'),
                        ),
                        ButtonSegment(
                          value: FusionCaptionDisplayMode.translated,
                          label: Text('Traduit'),
                        ),
                        ButtonSegment(
                          value: FusionCaptionDisplayMode.both,
                          label: Text('Les deux'),
                        ),
                      ],
                      selected: {session.captionDisplayMode},
                      onSelectionChanged: (s) {
                        session.setCaptionDisplayMode(s.first);
                        onChanged();
                      },
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle('OMNI'),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const FunetIcon(FunetSymbols.graphicEq),
                      title: Text(session.omniPresence.labelFr),
                      subtitle: Text(
                        session.omniEnabledForSession
                            ? 'Actif pour cette Fusion (données de session temporaires)'
                            : 'Désactivé pour cette Fusion',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('OMNI pour cette Fusion'),
                      value: session.omniEnabledForSession,
                      onChanged: (v) {
                        session.setOmniEnabledForSession(v);
                        onChanged();
                      },
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final st in [
                          FusionOmniPresenceState.available,
                          FusionOmniPresenceState.listening,
                          FusionOmniPresenceState.analyzing,
                          FusionOmniPresenceState.unavailable,
                        ])
                          OutlinedButton(
                            onPressed: session.omniEnabledForSession
                                ? () {
                                    session.setOmniPresence(st);
                                    onChanged();
                                  }
                                : null,
                            child: Text(st.name),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _sectionTitle('Transcription'),
                    Row(
                      children: [
                        Text(
                          '${session.captionsInView().length} ligne(s)',
                          style: FunetTypography.labelSmall(),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            session.clearCaptionsInView();
                            onChanged();
                          },
                          child: const Text('Effacer'),
                        ),
                      ],
                    ),
                    ...session.captionsInView(limit: 20).reversed.map((line) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          session.showSpeakerInCaptions
                              ? line.speaker
                              : 'Caption',
                          style: FunetTypography.labelSmall(),
                        ),
                        subtitle: Text(_displayText(session, line)),
                        trailing: Text(
                          _time(line.at),
                          style: FunetTypography.labelSmall(),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    _sectionTitle('Contexte'),
                    if (session.currentTopic != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Sujet actuel : ${session.currentTopic}',
                          style: FunetTypography.bodySmall(),
                        ),
                      ),
                    ...session.contextEventsInView().reversed.map((e) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const FunetIcon(FunetSymbols.autoAwesome, size: 18),
                        title: Text(e.title),
                        subtitle: Text(
                          '${e.typeLabelFr}'
                          '${e.detail != null ? ' · ${e.detail}' : ''}',
                        ),
                        trailing: Text(_time(e.at)),
                        onTap: () {
                          session.dismissContextEvent(e.id);
                          onChanged();
                        },
                      );
                    }),
                    if (session.contextEventsInView().isEmpty)
                      Text(
                        'Aucun événement contextuel',
                        style: FunetTypography.labelSmall(),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Simulation UI — STT / traduction réelle via OMNI plus tard. '
                      'Surface : fusionCaption.',
                      style: FunetTypography.labelSmall(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    },
  );
}

Widget _sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: FunetTypography.labelLarge()),
    );

String _displayText(FusionSessionController session, FusionCaptionLine line) {
  switch (session.captionDisplayMode) {
    case FusionCaptionDisplayMode.original:
      return line.originalText;
    case FusionCaptionDisplayMode.translated:
      return line.translatedText ?? line.originalText;
    case FusionCaptionDisplayMode.both:
      final tr = line.translatedText;
      if (tr == null || tr == line.originalText) return line.originalText;
      return '${line.originalText}\n$tr';
  }
}

String _time(DateTime at) {
  final h = at.hour.toString().padLeft(2, '0');
  final m = at.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
