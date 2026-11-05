import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_activity_panels.dart';

/// Universal Action Sheet Fusion — partage / activités / collaboration.
Future<void> showFusionActionSheet({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
  required VoidCallback onOpenActivity,
  VoidCallback? onReact,
  VoidCallback? onOpenCommunication,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: AnimatedBuilder(
          animation: session,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  const SizedBox(height: 14),
                  Text('Actions Fusion', style: FunetTypography.titleMedium()),
                  const SizedBox(height: 4),
                  Text(
                    session.viewingRoom.name,
                    style: FunetTypography.labelSmall(),
                  ),
                  const SizedBox(height: 16),
                  Text('Partager', style: FunetTypography.labelLarge()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (session.canShare) ...[
                        _ActionChip(
                          icon: FunetSymbols.videocam,
                          label: 'Écran',
                          onTap: () async {
                            Navigator.pop(ctx);
                            await _shareScreenFlow(context, session, onChanged);
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.photo,
                          label: 'Photo',
                          onTap: () {
                            session.shareContent(
                              type: FusionStageContentType.photo,
                              title: 'Photo simulée',
                              subtitle: 'Aperçu local',
                            );
                            onChanged();
                            Navigator.pop(ctx);
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.playCircle,
                          label: 'Vidéo',
                          onTap: () {
                            session.shareContent(
                              type: FusionStageContentType.video,
                              title: 'Clip simulé',
                            );
                            onChanged();
                            Navigator.pop(ctx);
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.attachFile,
                          label: 'Fichier',
                          onTap: () async {
                            Navigator.pop(ctx);
                            await _shareFileFlow(context, session, onChanged);
                          },
                        ),
                      ],
                      if (session.viewingSharedContent != null)
                        _ActionChip(
                          icon: FunetSymbols.stop,
                          label: 'Arrêter',
                          danger: true,
                          onTap: () {
                            session.stopSharing();
                            onChanged();
                            Navigator.pop(ctx);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Activités', style: FunetTypography.labelLarge()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (session.canCreateActivities) ...[
                        _ActionChip(
                          icon: FunetSymbols.playCircle,
                          label: 'Watch',
                          onTap: () {
                            session.createWatchTogether();
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.volumeUp,
                          label: 'Listen',
                          onTap: () {
                            session.createListenTogether();
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.leaderboard,
                          label: 'Sondage',
                          onTap: () async {
                            Navigator.pop(ctx);
                            await showCreatePollSheet(
                              context: context,
                              session: session,
                              onChanged: onChanged,
                              onOpen: onOpenActivity,
                            );
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.autoAwesome,
                          label: 'Quiz',
                          onTap: () async {
                            Navigator.pop(ctx);
                            await showCreateQuizSheet(
                              context: context,
                              session: session,
                              onChanged: onChanged,
                              onOpen: onOpenActivity,
                            );
                          },
                        ),
                      ],
                      if (session.canReact)
                        _ActionChip(
                          icon: FunetSymbols.favorite,
                          label: 'Réagir',
                          onTap: () {
                            Navigator.pop(ctx);
                            onReact?.call();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Communication', style: FunetTypography.labelLarge()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ActionChip(
                        icon: FunetSymbols.language,
                        label: 'Captions',
                        onTap: () {
                          Navigator.pop(ctx);
                          session.setCaptionsEnabled(!session.captionsActive);
                          onChanged();
                        },
                      ),
                      _ActionChip(
                        icon: FunetSymbols.language,
                        label: 'Traduction',
                        onTap: () {
                          Navigator.pop(ctx);
                          session.setTranslationEnabled(
                            !session.translationActive,
                          );
                          onChanged();
                        },
                      ),
                      _ActionChip(
                        icon: FunetSymbols.graphicEq,
                        label: 'Panneau',
                        onTap: () {
                          Navigator.pop(ctx);
                          onOpenCommunication?.call();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Collaborer', style: FunetTypography.labelLarge()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (session.canInteractActivities) ...[
                        _ActionChip(
                          icon: FunetSymbols.edit,
                          label: 'Notes',
                          onTap: () {
                            session.openCollaboration(FusionActivityType.notes);
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.checkCircle,
                          label: 'Tâches',
                          onTap: () {
                            session.openCollaboration(FusionActivityType.tasks);
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                      ],
                      if (session.canCreateActivities) ...[
                        _ActionChip(
                          icon: FunetSymbols.autoStories,
                          label: 'Document',
                          onTap: () {
                            session.openCollaboration(
                              FusionActivityType.document,
                            );
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                        _ActionChip(
                          icon: FunetSymbols.editSquare,
                          label: 'Whiteboard',
                          onTap: () {
                            session.openCollaboration(
                              FusionActivityType.whiteboard,
                            );
                            onChanged();
                            Navigator.pop(ctx);
                            onOpenActivity();
                          },
                        ),
                      ],
                    ],
                  ),
                  if (session.viewingActivity != null) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        onOpenActivity();
                      },
                      child: Text(
                        'Ouvrir · ${session.viewingActivity!.displayTitle}',
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

Future<void> _shareScreenFlow(
  BuildContext context,
  FusionSessionController session,
  VoidCallback onChanged,
) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Partager mon écran', style: FunetTypography.titleSmall()),
              subtitle: const Text('Simulation locale — aucune capture réelle'),
            ),
            ListTile(
              leading: const FunetIcon(FunetSymbols.wallpaper),
              title: const Text('Écran entier'),
              onTap: () => Navigator.pop(ctx, 'Écran entier'),
            ),
            ListTile(
              leading: const FunetIcon(FunetSymbols.gridView),
              title: const Text('Fenêtre'),
              onTap: () => Navigator.pop(ctx, 'Fenêtre'),
            ),
            ListTile(
              leading: const FunetIcon(FunetSymbols.hub),
              title: const Text('Application'),
              onTap: () => Navigator.pop(ctx, 'Application'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
  if (choice == null) return;
  session.shareContent(
    type: FusionStageContentType.screen,
    title: 'Écran partagé',
    subtitle: choice,
  );
  onChanged();
}

Future<void> _shareFileFlow(
  BuildContext context,
  FusionSessionController session,
  VoidCallback onChanged,
) async {
  const files = [
    ('Brief_Fusion.pdf', 'PDF'),
    ('Roadmap.docx', 'Document'),
    ('Pitch.pptx', 'Présentation'),
    ('Moodboard.png', 'Image'),
  ];
  final choice = await showModalBottomSheet<(String, String)>(
    context: context,
    backgroundColor: FunetColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Partager un fichier (simulé)',
                style: FunetTypography.titleSmall(),
              ),
            ),
            for (final f in files)
              ListTile(
                leading: const FunetIcon(FunetSymbols.attachFile),
                title: Text(f.$1),
                subtitle: Text(f.$2),
                onTap: () => Navigator.pop(ctx, f),
              ),
          ],
        ),
      );
    },
  );
  if (choice == null) return;
  session.shareContent(
    type: FusionStageContentType.document,
    title: choice.$1,
    subtitle: choice.$2,
  );
  onChanged();
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: danger
          ? FunetColorRoles.destructiveAction.withValues(alpha: 0.12)
          : FunetColorRoles.neutralSurfaceStrong,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetIcon(
                icon,
                size: 18,
                color: danger
                    ? FunetColorRoles.destructiveAction
                    : FunetColorRoles.secondaryText,
              ),
              const SizedBox(width: 8),
              Text(label, style: FunetTypography.labelMedium()),
            ],
          ),
        ),
      ),
    );
  }
}
