enum JarvisMessageRole { user, jarvis }

enum JarvisFeedback { none, useful, notUseful }

enum JarvisMessageType { text, voiceTranscript }

class JarvisChatMessage {
  JarvisChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.isStreaming = false,
    this.isError = false,
    this.isStopped = false,
    this.sourceLabel,
    this.feedback = JarvisFeedback.none,
    this.messageType = JarvisMessageType.text,
    this.fromVoice = false,
    this.parentMessageId,
    this.isDeleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final JarvisMessageRole role;
  String text;
  bool isStreaming;
  bool isError;
  bool isStopped;
  String? sourceLabel;
  JarvisFeedback feedback;
  JarvisMessageType messageType;
  bool fromVoice;
  String? parentMessageId;
  bool isDeleted;
  final DateTime createdAt;

  JarvisChatMessage copyWith({
    String? text,
    bool? isStreaming,
    bool? isError,
    bool? isStopped,
    String? sourceLabel,
    JarvisFeedback? feedback,
    bool? isDeleted,
  }) {
    return JarvisChatMessage(
      id: id,
      role: role,
      text: text ?? this.text,
      isStreaming: isStreaming ?? this.isStreaming,
      isError: isError ?? this.isError,
      isStopped: isStopped ?? this.isStopped,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      feedback: feedback ?? this.feedback,
      messageType: messageType,
      fromVoice: fromVoice,
      parentMessageId: parentMessageId,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
    );
  }
}

class JarvisConversation {
  JarvisConversation({
    required this.id,
    required this.title,
    List<JarvisChatMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.projectId,
    this.isPinned = false,
    this.isArchived = false,
    this.deletedAt,
  })  : messages = messages ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  final List<JarvisChatMessage> messages;
  final DateTime createdAt;
  DateTime updatedAt;
  String? projectId;
  bool isPinned;
  bool isArchived;
  DateTime? deletedAt;

  bool get isInTrash => deletedAt != null;

  String get preview {
    for (final m in messages.reversed) {
      if (!m.isDeleted && m.text.trim().isNotEmpty) {
        final t = m.text.trim();
        return t.length > 64 ? '${t.substring(0, 64)}…' : t;
      }
    }
    return 'Conversation vide';
  }
}

class JarvisProject {
  JarvisProject({
    required this.id,
    required this.title,
    this.description = '',
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isPinned = false,
    this.isArchived = false,
    this.deletedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  String description;
  final DateTime createdAt;
  DateTime updatedAt;
  bool isPinned;
  bool isArchived;
  DateTime? deletedAt;

  bool get isInTrash => deletedAt != null;
}

/// Groupes d’historique pour l’UI.
enum JarvisHistoryBucket {
  today,
  yesterday,
  last7Days,
  last30Days,
  older,
}

extension JarvisHistoryBucketLabel on JarvisHistoryBucket {
  String get label {
    switch (this) {
      case JarvisHistoryBucket.today:
        return 'Aujourd’hui';
      case JarvisHistoryBucket.yesterday:
        return 'Hier';
      case JarvisHistoryBucket.last7Days:
        return '7 derniers jours';
      case JarvisHistoryBucket.last30Days:
        return '30 derniers jours';
      case JarvisHistoryBucket.older:
        return 'Plus ancien';
    }
  }
}

JarvisHistoryBucket jarvisHistoryBucketFor(DateTime date, DateTime now) {
  final startToday = DateTime(now.year, now.month, now.day);
  final startYesterday = startToday.subtract(const Duration(days: 1));
  if (!date.isBefore(startToday)) return JarvisHistoryBucket.today;
  if (!date.isBefore(startYesterday)) return JarvisHistoryBucket.yesterday;
  if (!date.isBefore(startToday.subtract(const Duration(days: 7)))) {
    return JarvisHistoryBucket.last7Days;
  }
  if (!date.isBefore(startToday.subtract(const Duration(days: 30)))) {
    return JarvisHistoryBucket.last30Days;
  }
  return JarvisHistoryBucket.older;
}
