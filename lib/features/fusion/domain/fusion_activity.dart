/// Activités Fusion locales (UI simulée — pas de sync réseau).
enum FusionActivityType {
  none,
  watch,
  listen,
  poll,
  quiz,
  notes,
  document,
  tasks,
  whiteboard,
}

enum FusionActivityLifecycle {
  idle,
  created,
  started,
  active,
  paused,
  ended,
  closed,
}

enum FusionMediaPlayState {
  stopped,
  playing,
  paused,
  ended,
}

enum FusionTaskStatus {
  todo,
  inProgress,
  done,
}

extension FusionActivityTypeLabel on FusionActivityType {
  String get labelFr {
    switch (this) {
      case FusionActivityType.none:
        return 'Aucune';
      case FusionActivityType.watch:
        return 'Watch Together';
      case FusionActivityType.listen:
        return 'Listen Together';
      case FusionActivityType.poll:
        return 'Sondage';
      case FusionActivityType.quiz:
        return 'Quiz';
      case FusionActivityType.notes:
        return 'Notes';
      case FusionActivityType.document:
        return 'Document';
      case FusionActivityType.tasks:
        return 'Tâches';
      case FusionActivityType.whiteboard:
        return 'Whiteboard';
    }
  }

  String get bannerEmoji {
    switch (this) {
      case FusionActivityType.watch:
        return '🎬';
      case FusionActivityType.listen:
        return '🎧';
      case FusionActivityType.poll:
        return '📊';
      case FusionActivityType.quiz:
        return '❓';
      case FusionActivityType.notes:
        return '📝';
      case FusionActivityType.document:
        return '📄';
      case FusionActivityType.tasks:
        return '✅';
      case FusionActivityType.whiteboard:
        return '🖌️';
      case FusionActivityType.none:
        return '';
    }
  }

  bool get occupiesStage =>
      this == FusionActivityType.watch ||
      this == FusionActivityType.listen ||
      this == FusionActivityType.poll ||
      this == FusionActivityType.quiz;
}

class FusionPollOption {
  FusionPollOption({required this.id, required this.label});

  final String id;
  final String label;
  final Set<String> voterIds = {};

  int get votes => voterIds.length;
}

class FusionPollData {
  FusionPollData({
    required this.question,
    required this.options,
    this.multiSelect = false,
  });

  final String question;
  final List<FusionPollOption> options;
  final bool multiSelect;
  bool closed = false;

  int get totalVotes {
    final ids = <String>{};
    for (final o in options) {
      ids.addAll(o.voterIds);
    }
    return ids.length;
  }
}

class FusionQuizData {
  FusionQuizData({
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final Map<String, int> answers = {};
  bool revealed = false;
}

class FusionMediaData {
  FusionMediaData({
    required this.title,
    this.artist,
    this.durationSeconds = 180,
    this.progressSeconds = 0,
    this.playState = FusionMediaPlayState.stopped,
  });

  String title;
  String? artist;
  int durationSeconds;
  int progressSeconds;
  FusionMediaPlayState playState;
}

class FusionNotesData {
  FusionNotesData({this.title = 'Notes Fusion', this.body = ''});

  String title;
  String body;
}

class FusionDocumentData {
  FusionDocumentData({
    required this.title,
    this.fileType = 'PDF',
    this.owner,
  });

  String title;
  String fileType;
  String? owner;
}

class FusionTaskItem {
  FusionTaskItem({
    required this.id,
    required this.title,
    this.assignee,
    this.status = FusionTaskStatus.todo,
    this.priority = 1,
  });

  final String id;
  String title;
  String? assignee;
  FusionTaskStatus status;
  int priority;
}

class FusionTasksData {
  FusionTasksData({List<FusionTaskItem>? items}) : items = items ?? [];

  final List<FusionTaskItem> items;
}

/// Activité active d'une room (isolée Main vs Breakout).
class FusionActivity {
  FusionActivity({
    required this.id,
    required this.type,
    required this.createdBy,
    this.lifecycle = FusionActivityLifecycle.created,
    this.title,
    this.poll,
    this.quiz,
    this.media,
    this.notes,
    this.document,
    this.tasks,
  });

  final String id;
  final FusionActivityType type;
  final String createdBy;
  FusionActivityLifecycle lifecycle;
  String? title;
  FusionPollData? poll;
  FusionQuizData? quiz;
  FusionMediaData? media;
  FusionNotesData? notes;
  FusionDocumentData? document;
  FusionTasksData? tasks;

  bool get isActive =>
      lifecycle == FusionActivityLifecycle.active ||
      lifecycle == FusionActivityLifecycle.started ||
      lifecycle == FusionActivityLifecycle.paused;

  String get displayTitle => title?.trim().isNotEmpty == true
      ? title!
      : type.labelFr;
}
