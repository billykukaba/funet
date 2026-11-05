/// Contrats d'affichage Recap Fusion (FUNET corps — pas de raisonnement).
///
/// Les données viennent de OMNI Core `FusionRecap` via le bridge.
library;

class FusionRecapViewData {
  const FusionRecapViewData({
    this.title,
    this.durationLabel,
    this.participants = const [],
    this.subjects = const [],
    this.decisions = const [],
    this.tasks = const [],
    this.questions = const [],
    this.events = const [],
    this.nextSteps = const [],
    this.level = 'STANDARD',
    this.empty = false,
    this.message = '',
  });

  final String? title;
  final String? durationLabel;
  final List<String> participants;
  final List<String> subjects;
  final List<String> decisions;
  final List<FusionRecapTaskView> tasks;
  final List<String> questions;
  final List<String> events;
  final List<String> nextSteps;
  final String level;
  final bool empty;
  final String message;

  factory FusionRecapViewData.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const FusionRecapViewData(empty: true, message: 'Recap vide.');
    }
    final tasksRaw = (json['tasks'] as List?) ?? const [];
    return FusionRecapViewData(
      title: json['title'] as String?,
      durationLabel: json['duration_label'] as String?,
      participants: [
        for (final p in (json['participants'] as List?) ?? const [])
          if (p is Map) (p['name'] as String? ?? '') else '$p',
      ].where((e) => e.isNotEmpty).toList(),
      subjects: [
        for (final s in (json['subjects'] as List?) ?? const []) '$s',
      ],
      decisions: [
        for (final d in (json['decisions'] as List?) ?? const [])
          if (d is Map) (d['text'] as String? ?? '') else '$d',
      ].where((e) => e.isNotEmpty).toList(),
      tasks: [
        for (final t in tasksRaw)
          if (t is Map<String, dynamic>)
            FusionRecapTaskView(
              text: t['text'] as String? ?? '',
              assignee: t['assignee'] as String?,
              due: t['due'] as String?,
              ambiguous: t['ambiguous_assignee'] as bool? ?? false,
            ),
      ],
      questions: [
        for (final q in (json['questions'] as List?) ?? const [])
          if (q is Map) (q['text'] as String? ?? '') else '$q',
      ].where((e) => e.isNotEmpty).toList(),
      events: [
        for (final e in (json['events'] as List?) ?? const []) '$e',
      ],
      nextSteps: [
        for (final n in (json['next_steps'] as List?) ?? const []) '$n',
      ],
      level: json['level'] as String? ?? 'STANDARD',
      empty: json['empty'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }
}

class FusionRecapTaskView {
  const FusionRecapTaskView({
    required this.text,
    this.assignee,
    this.due,
    this.ambiguous = false,
  });

  final String text;
  final String? assignee;
  final String? due;
  final bool ambiguous;
}
