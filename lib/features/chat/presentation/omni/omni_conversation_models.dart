enum OmniMessageRole { user, omni }

enum OmniFeedback { none, useful, notUseful }

enum OmniMessageType { text, voiceTranscript }

class OmniChatMessage {
  OmniChatMessage({
    required this.id,
    required this.role,
    required this.text,
    this.isStreaming = false,
    this.isError = false,
    this.isStopped = false,
    this.sourceLabel,
    this.feedback = OmniFeedback.none,
    this.messageType = OmniMessageType.text,
    this.fromVoice = false,
    this.parentMessageId,
    this.isDeleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final OmniMessageRole role;
  String text;
  bool isStreaming;
  bool isError;
  bool isStopped;
  String? sourceLabel;
  OmniFeedback feedback;
  OmniMessageType messageType;
  bool fromVoice;
  String? parentMessageId;
  bool isDeleted;
  final DateTime createdAt;

  OmniChatMessage copyWith({
    String? text,
    bool? isStreaming,
    bool? isError,
    bool? isStopped,
    String? sourceLabel,
    OmniFeedback? feedback,
    bool? isDeleted,
  }) {
    return OmniChatMessage(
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

class OmniConversation {
  OmniConversation({
    required this.id,
    required this.title,
    List<OmniChatMessage>? messages,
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
  final List<OmniChatMessage> messages;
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

class OmniProject {
  OmniProject({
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
enum OmniHistoryBucket {
  today,
  yesterday,
  last7Days,
  last30Days,
  older,
}

extension OmniHistoryBucketLabel on OmniHistoryBucket {
  String get label {
    switch (this) {
      case OmniHistoryBucket.today:
        return 'Aujourd’hui';
      case OmniHistoryBucket.yesterday:
        return 'Hier';
      case OmniHistoryBucket.last7Days:
        return '7 derniers jours';
      case OmniHistoryBucket.last30Days:
        return '30 derniers jours';
      case OmniHistoryBucket.older:
        return 'Plus ancien';
    }
  }
}

OmniHistoryBucket omniHistoryBucketFor(DateTime date, DateTime now) {
  final startToday = DateTime(now.year, now.month, now.day);
  final startYesterday = startToday.subtract(const Duration(days: 1));
  if (!date.isBefore(startToday)) return OmniHistoryBucket.today;
  if (!date.isBefore(startYesterday)) return OmniHistoryBucket.yesterday;
  if (!date.isBefore(startToday.subtract(const Duration(days: 7)))) {
    return OmniHistoryBucket.last7Days;
  }
  if (!date.isBefore(startToday.subtract(const Duration(days: 30)))) {
    return OmniHistoryBucket.last30Days;
  }
  return OmniHistoryBucket.older;
}
