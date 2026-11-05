import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';

Future<void> showFusionActivityPanel({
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
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return AnimatedBuilder(
            animation: session,
            builder: (context, _) {
              final activity = session.viewingActivity;
              if (activity == null) {
                return Center(
                  child: Text(
                    'Aucune activité',
                    style: FunetTypography.bodyMedium(),
                  ),
                );
              }
              return SafeArea(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${activity.type.bannerEmoji} ${activity.displayTitle}',
                            style: FunetTypography.titleMedium(),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Fermer l’activité',
                          onPressed: () {
                            session.stopActivity();
                            onChanged();
                            Navigator.pop(ctx);
                          },
                          icon: const FunetIcon(FunetSymbols.close),
                        ),
                      ],
                    ),
                    Text(
                      'Room · ${session.viewingRoom.name}',
                      style: FunetTypography.labelSmall(),
                    ),
                    const SizedBox(height: 12),
                    if (activity.type == FusionActivityType.watch ||
                        activity.type == FusionActivityType.listen)
                      _MediaPanel(session: session, activity: activity)
                    else if (activity.type == FusionActivityType.poll)
                      _PollPanel(session: session, activity: activity)
                    else if (activity.type == FusionActivityType.quiz)
                      _QuizPanel(session: session, activity: activity)
                    else if (activity.type == FusionActivityType.notes)
                      _NotesPanel(session: session, activity: activity)
                    else if (activity.type == FusionActivityType.document)
                      _DocumentPanel(activity: activity)
                    else if (activity.type == FusionActivityType.tasks)
                      _TasksPanel(session: session, activity: activity)
                    else if (activity.type == FusionActivityType.whiteboard)
                      const _WhiteboardPlaceholder()
                    else
                      Text(
                        'Activité non supportée',
                        style: FunetTypography.bodyMedium(),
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

Future<void> showCreatePollSheet({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
  required VoidCallback onOpen,
}) async {
  final q = TextEditingController(text: 'Quelle est votre préférence ?');
  final o1 = TextEditingController(text: 'Option A');
  final o2 = TextEditingController(text: 'Option B');
  final o3 = TextEditingController(text: 'Option C');
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Nouveau sondage'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: q, decoration: const InputDecoration(labelText: 'Question')),
            TextField(controller: o1, decoration: const InputDecoration(labelText: 'Option 1')),
            TextField(controller: o2, decoration: const InputDecoration(labelText: 'Option 2')),
            TextField(controller: o3, decoration: const InputDecoration(labelText: 'Option 3')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lancer')),
      ],
    ),
  );
  if (ok != true) return;
  session.createPoll(
    question: q.text,
    options: [o1.text, o2.text, o3.text],
  );
  onChanged();
  onOpen();
}

Future<void> showCreateQuizSheet({
  required BuildContext context,
  required FusionSessionController session,
  required VoidCallback onChanged,
  required VoidCallback onOpen,
}) async {
  final q = TextEditingController(text: 'Capitale de la France ?');
  final o1 = TextEditingController(text: 'Lyon');
  final o2 = TextEditingController(text: 'Paris');
  final o3 = TextEditingController(text: 'Marseille');
  var correct = 1;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setLocal) {
        return AlertDialog(
          title: const Text('Nouveau quiz'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: q, decoration: const InputDecoration(labelText: 'Question')),
                TextField(controller: o1, decoration: const InputDecoration(labelText: 'Option 1')),
                TextField(controller: o2, decoration: const InputDecoration(labelText: 'Option 2')),
                TextField(controller: o3, decoration: const InputDecoration(labelText: 'Option 3')),
                const SizedBox(height: 8),
                Text('Bonne réponse', style: FunetTypography.labelSmall()),
                for (var i = 0; i < 3; i++)
                  RadioListTile<int>(
                    value: i,
                    groupValue: correct,
                    onChanged: (v) => setLocal(() => correct = v ?? 0),
                    title: Text('Option ${i + 1}'),
                    dense: true,
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Lancer')),
          ],
        );
      },
    ),
  );
  if (ok != true) return;
  session.createQuiz(
    question: q.text,
    options: [o1.text, o2.text, o3.text],
    correctIndex: correct,
  );
  onChanged();
  onOpen();
}

class _MediaPanel extends StatelessWidget {
  const _MediaPanel({required this.session, required this.activity});

  final FusionSessionController session;
  final FusionActivity activity;

  @override
  Widget build(BuildContext context) {
    final media = activity.media!;
    final playing = media.playState == FusionMediaPlayState.playing;
    final progress = media.durationSeconds == 0
        ? 0.0
        : media.progressSeconds / media.durationSeconds;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: FunetColorRoles.neutralSurfaceStrong,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: FunetIcon(
              activity.type == FusionActivityType.listen
                  ? FunetSymbols.volumeUp
                  : FunetSymbols.playCircle,
              size: 42,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(media.title, style: FunetTypography.titleSmall()),
        if (media.artist != null)
          Text(media.artist!, style: FunetTypography.labelSmall()),
        const SizedBox(height: 8),
        Slider(
          value: progress.clamp(0.0, 1.0),
          onChanged: (v) {
            session.seekMedia((v * media.durationSeconds).round());
          },
        ),
        Text(
          '${_fmt(media.progressSeconds)} / ${_fmt(media.durationSeconds)} · '
          '${session.countInRoom(session.viewingRoomId)} participants',
          style: FunetTypography.labelSmall(),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.icon(
              onPressed: () {
                session.setMediaPlayState(
                  playing
                      ? FusionMediaPlayState.paused
                      : FusionMediaPlayState.playing,
                );
              },
              icon: FunetIcon(playing ? FunetSymbols.pause : FunetSymbols.playArrow),
              label: Text(playing ? 'Pause' : 'Play'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () =>
                  session.setMediaPlayState(FusionMediaPlayState.stopped),
              child: const Text('Stop'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () {
                session.seekMedia(0);
                session.setMediaPlayState(FusionMediaPlayState.playing);
              },
              child: const Text('Restart'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Lecture simulée — aucune synchronisation réseau.',
          style: FunetTypography.labelSmall(),
        ),
      ],
    );
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final r = s % 60;
    return '$m:${r.toString().padLeft(2, '0')}';
  }
}

class _PollPanel extends StatelessWidget {
  const _PollPanel({required this.session, required this.activity});

  final FusionSessionController session;
  final FusionActivity activity;

  @override
  Widget build(BuildContext context) {
    final poll = activity.poll!;
    final total = poll.options.fold<int>(0, (a, o) => a + o.votes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(poll.question, style: FunetTypography.titleSmall()),
        const SizedBox(height: 12),
        for (final o in poll.options) ...[
          ListTile(
            title: Text(o.label),
            subtitle: LinearProgressIndicator(
              value: total == 0 ? 0 : o.votes / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            trailing: Text(
              '${o.votes} · ${total == 0 ? 0 : ((o.votes / total) * 100).round()}%',
            ),
            onTap: poll.closed
                ? null
                : () => session.votePoll(o.id),
          ),
        ],
        if (session.canCreateActivities && !poll.closed)
          FilledButton(
            onPressed: () => session.closePoll(),
            child: const Text('Terminer le sondage'),
          ),
        if (poll.closed)
          Text('Sondage terminé', style: FunetTypography.labelSmall()),
      ],
    );
  }
}

class _QuizPanel extends StatelessWidget {
  const _QuizPanel({required this.session, required this.activity});

  final FusionSessionController session;
  final FusionActivity activity;

  @override
  Widget build(BuildContext context) {
    final quiz = activity.quiz!;
    final mine = quiz.answers[session.localDisplayName];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(quiz.question, style: FunetTypography.titleSmall()),
        const SizedBox(height: 12),
        for (var i = 0; i < quiz.options.length; i++)
          ListTile(
            selected: mine == i,
            title: Text(quiz.options[i]),
            trailing: quiz.revealed
                ? FunetIcon(
                    i == quiz.correctIndex
                        ? FunetSymbols.checkCircle
                        : FunetSymbols.close,
                    color: i == quiz.correctIndex
                        ? FunetColorRoles.successState
                        : FunetColorRoles.destructiveAction,
                  )
                : null,
            onTap: quiz.revealed ? null : () => session.answerQuiz(i),
          ),
        if (mine != null && quiz.revealed)
          Text(
            mine == quiz.correctIndex ? 'Bonne réponse' : 'Mauvaise réponse',
            style: FunetTypography.labelLarge(),
          ),
        if (session.canCreateActivities && !quiz.revealed)
          FilledButton(
            onPressed: () => session.revealQuiz(),
            child: const Text('Révéler la réponse'),
          ),
      ],
    );
  }
}

class _NotesPanel extends StatefulWidget {
  const _NotesPanel({required this.session, required this.activity});

  final FusionSessionController session;
  final FusionActivity activity;

  @override
  State<_NotesPanel> createState() => _NotesPanelState();
}

class _NotesPanelState extends State<_NotesPanel> {
  late final TextEditingController _title;
  late final TextEditingController _body;

  @override
  void initState() {
    super.initState();
    final n = widget.activity.notes!;
    _title = TextEditingController(text: n.title);
    _body = TextEditingController(text: n.body);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Titre'),
          onChanged: (v) => widget.session.updateNotes(title: v),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _body,
          minLines: 6,
          maxLines: 12,
          decoration: const InputDecoration(
            labelText: 'Notes',
            alignLabelWithHint: true,
          ),
          onChanged: (v) => widget.session.updateNotes(body: v),
        ),
        const SizedBox(height: 8),
        Text(
          'Notes locales — pas de sync multi-utilisateur.',
          style: FunetTypography.labelSmall(),
        ),
      ],
    );
  }
}

class _DocumentPanel extends StatelessWidget {
  const _DocumentPanel({required this.activity});

  final FusionActivity activity;

  @override
  Widget build(BuildContext context) {
    final doc = activity.document!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const FunetIcon(FunetSymbols.autoStories),
          title: Text(doc.title),
          subtitle: Text('${doc.fileType} · ${doc.owner ?? '—'}'),
        ),
        Text(
          'Document partagé (simulé) — édition locale uniquement.',
          style: FunetTypography.labelSmall(),
        ),
      ],
    );
  }
}

class _TasksPanel extends StatelessWidget {
  const _TasksPanel({required this.session, required this.activity});

  final FusionSessionController session;
  final FusionActivity activity;

  @override
  Widget build(BuildContext context) {
    final tasks = activity.tasks!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in tasks.items)
          ListTile(
            title: Text(t.title),
            subtitle: Text(
              '${t.assignee ?? 'Non assigné'} · ${_statusLabel(t.status)}',
            ),
            trailing: PopupMenuButton<FusionTaskStatus>(
              onSelected: (s) => session.setTaskStatus(t.id, s),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: FusionTaskStatus.todo,
                  child: Text('À faire'),
                ),
                const PopupMenuItem(
                  value: FusionTaskStatus.inProgress,
                  child: Text('En cours'),
                ),
                const PopupMenuItem(
                  value: FusionTaskStatus.done,
                  child: Text('Terminé'),
                ),
              ],
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => session.createTask(
            'Tâche ${tasks.items.length + 1}',
            assignee: session.localDisplayName,
          ),
          icon: const FunetIcon(FunetSymbols.add, size: 18),
          label: const Text('Ajouter une tâche'),
        ),
      ],
    );
  }

  String _statusLabel(FusionTaskStatus s) {
    switch (s) {
      case FusionTaskStatus.todo:
        return 'À faire';
      case FusionTaskStatus.inProgress:
        return 'En cours';
      case FusionTaskStatus.done:
        return 'Terminé';
    }
  }
}

class _WhiteboardPlaceholder extends StatelessWidget {
  const _WhiteboardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'Whiteboard — bientôt disponible dans la collaboration Fusion',
        style: FunetTypography.bodyMedium(),
        textAlign: TextAlign.center,
      ),
    );
  }
}
