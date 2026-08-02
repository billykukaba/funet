import 'package:flutter/foundation.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_models.dart';

/// Sessions Jarvis locales (pas de sync multi-appareils).
///
/// Stockage en mémoire process — prêt pour un repository distant futur.
class JarvisConversationSession extends ChangeNotifier {
  JarvisConversationSession() {
    _ensureActive();
  }

  /// Instance partagée pour l’historique pendant la session app.
  static final JarvisConversationSession shared = JarvisConversationSession();

  final List<JarvisConversation> _conversations = [];
  final List<JarvisProject> _projects = [];
  String? _activeId;

  List<JarvisConversation> get conversations {
    final active = _conversations.where((c) => !c.isInTrash).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return List.unmodifiable(active);
  }

  List<JarvisConversation> get trashConversations {
    final list = _conversations.where((c) => c.isInTrash).toList()
      ..sort((a, b) =>
          (b.deletedAt ?? b.updatedAt).compareTo(a.deletedAt ?? a.updatedAt));
    return List.unmodifiable(list);
  }

  List<JarvisProject> get projects {
    final list = _projects.where((p) => !p.isInTrash).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return List.unmodifiable(list);
  }

  List<JarvisProject> get trashProjects {
    final list = _projects.where((p) => p.isInTrash).toList()
      ..sort((a, b) =>
          (b.deletedAt ?? b.updatedAt).compareTo(a.deletedAt ?? a.updatedAt));
    return List.unmodifiable(list);
  }

  JarvisConversation get active {
    _ensureActive();
    return _conversations.firstWhere(
      (c) => c.id == _activeId,
      orElse: () => _conversations.firstWhere((c) => !c.isInTrash),
    );
  }

  List<JarvisChatMessage> get messages =>
      active.messages.where((m) => !m.isDeleted).toList(growable: false);

  void _ensureActive() {
    if (_conversations.any((c) => !c.isInTrash)) {
      if (_activeId == null ||
          !_conversations.any((c) => c.id == _activeId && !c.isInTrash)) {
        _activeId = _conversations.firstWhere((c) => !c.isInTrash).id;
      }
      return;
    }
    final c = _emptyConversation();
    _conversations.add(c);
    _activeId = c.id;
  }

  JarvisConversation _emptyConversation() {
    final id = 'c-${DateTime.now().microsecondsSinceEpoch}';
    return JarvisConversation(
      id: id,
      title: 'Nouvelle conversation',
      messages: [],
    );
  }

  /// Accueil Jarvis : conversation réellement vide (aucun message).
  bool get showWelcomeHome => messages.isEmpty;

  void newConversation({String? projectId}) {
    final c = _emptyConversation()..projectId = projectId;
    _conversations.insert(0, c);
    _activeId = c.id;
    notifyListeners();
  }

  /// Réinitialise l’état (tests uniquement).
  void resetForTests() {
    _conversations.clear();
    _projects.clear();
    _activeId = null;
    _ensureActive();
    notifyListeners();
  }

  void selectConversation(String id) {
    final c = _findConversation(id);
    if (c == null) return;
    _activeId = id;
    notifyListeners();
  }

  void renameConversation(String id, String title) {
    final t = title.trim();
    if (t.isEmpty) return;
    final c = _findConversation(id);
    if (c == null) return;
    c.title = t;
    c.updatedAt = DateTime.now();
    notifyListeners();
  }

  void pinConversation(String id, {required bool pinned}) {
    final c = _findConversation(id);
    if (c == null) return;
    c.isPinned = pinned;
    c.updatedAt = DateTime.now();
    notifyListeners();
  }

  void archiveConversation(String id, {required bool archived}) {
    final c = _findConversation(id);
    if (c == null) return;
    c.isArchived = archived;
    c.updatedAt = DateTime.now();
    notifyListeners();
  }

  void assignConversationToProject(String conversationId, String? projectId) {
    final c = _findConversation(conversationId);
    if (c == null) return;
    c.projectId = projectId;
    c.updatedAt = DateTime.now();
    notifyListeners();
  }

  void addMessage(JarvisChatMessage message) {
    active.messages.add(message);
    active.updatedAt = DateTime.now();
    if (message.role == JarvisMessageRole.user &&
        active.title == 'Nouvelle conversation') {
      final t = message.text.trim();
      active.title = t.length > 42 ? '${t.substring(0, 42)}…' : t;
    }
    notifyListeners();
  }

  void updateMessage(String id, void Function(JarvisChatMessage m) mutate) {
    final i = active.messages.indexWhere((m) => m.id == id);
    if (i < 0) return;
    mutate(active.messages[i]);
    active.updatedAt = DateTime.now();
    notifyListeners();
  }

  /// Suppression sélective d’un message (reste dans la liste, masqué).
  void softDeleteMessage(String messageId) {
    updateMessage(messageId, (m) => m.isDeleted = true);
  }

  /// Supprime le tour user + réponse Jarvis liée (parent ou suivant).
  void softDeleteTurn(String messageId) {
    final list = active.messages;
    final i = list.indexWhere((m) => m.id == messageId);
    if (i < 0) return;
    final msg = list[i];
    msg.isDeleted = true;
    if (msg.role == JarvisMessageRole.user) {
      for (var j = i + 1; j < list.length; j++) {
        if (list[j].role == JarvisMessageRole.jarvis) {
          list[j].isDeleted = true;
          break;
        }
        if (list[j].role == JarvisMessageRole.user) break;
      }
    } else if (msg.parentMessageId != null) {
      softDeleteMessage(msg.parentMessageId!);
    }
    active.updatedAt = DateTime.now();
    notifyListeners();
  }

  /// Déplace une conversation vers la corbeille.
  void moveConversationToTrash(String id) {
    final c = _findConversation(id);
    if (c == null) return;
    c.deletedAt = DateTime.now();
    if (_activeId == id) {
      _activeId = null;
      _ensureActive();
    }
    notifyListeners();
  }

  void restoreConversation(String id) {
    JarvisConversation? c;
    for (final item in _conversations) {
      if (item.id == id) {
        c = item;
        break;
      }
    }
    if (c == null) return;
    c.deletedAt = null;
    c.updatedAt = DateTime.now();
    notifyListeners();
  }

  void permanentlyDeleteConversation(String id) {
    _conversations.removeWhere((c) => c.id == id);
    if (_activeId == id) {
      _activeId = null;
      _ensureActive();
    }
    notifyListeners();
  }

  void emptyTrash() {
    _conversations.removeWhere((c) => c.isInTrash);
    _projects.removeWhere((p) => p.isInTrash);
    notifyListeners();
  }

  JarvisProject createProject({
    required String title,
    String description = '',
  }) {
    final p = JarvisProject(
      id: 'p-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim().isEmpty ? 'Nouveau projet' : title.trim(),
      description: description.trim(),
    );
    _projects.insert(0, p);
    notifyListeners();
    return p;
  }

  void renameProject(String id, String title) {
    final p = _findProject(id);
    if (p == null) return;
    final t = title.trim();
    if (t.isEmpty) return;
    p.title = t;
    p.updatedAt = DateTime.now();
    notifyListeners();
  }

  void pinProject(String id, {required bool pinned}) {
    final p = _findProject(id);
    if (p == null) return;
    p.isPinned = pinned;
    p.updatedAt = DateTime.now();
    notifyListeners();
  }

  void moveProjectToTrash(
    String id, {
    required bool deleteLinkedConversations,
  }) {
    final p = _findProject(id);
    if (p == null) return;
    p.deletedAt = DateTime.now();
    if (deleteLinkedConversations) {
      for (final c in _conversations) {
        if (c.projectId == id && !c.isInTrash) {
          c.deletedAt = DateTime.now();
        }
      }
    } else {
      for (final c in _conversations) {
        if (c.projectId == id) c.projectId = null;
      }
    }
    if (_activeId != null &&
        _conversations.any((c) => c.id == _activeId && c.isInTrash)) {
      _activeId = null;
      _ensureActive();
    }
    notifyListeners();
  }

  void restoreProject(String id) {
    JarvisProject? p;
    for (final item in _projects) {
      if (item.id == id) {
        p = item;
        break;
      }
    }
    if (p == null) return;
    p.deletedAt = null;
    p.updatedAt = DateTime.now();
    notifyListeners();
  }

  List<JarvisConversation> conversationsForProject(String projectId) {
    return conversations.where((c) => c.projectId == projectId).toList();
  }

  List<JarvisConversation> search({
    required String query,
    bool pinnedOnly = false,
    bool archivedOnly = false,
    bool voiceOnly = false,
  }) {
    final q = query.trim().toLowerCase();
    return conversations.where((c) {
      if (pinnedOnly && !c.isPinned) return false;
      if (archivedOnly && !c.isArchived) return false;
      if (voiceOnly &&
          !c.messages.any((m) =>
              !m.isDeleted &&
              m.messageType == JarvisMessageType.voiceTranscript)) {
        return false;
      }
      if (q.isEmpty) return !c.isArchived || archivedOnly;
      if (c.title.toLowerCase().contains(q)) return true;
      for (final m in c.messages) {
        if (!m.isDeleted && m.text.toLowerCase().contains(q)) return true;
      }
      return false;
    }).toList();
  }

  Map<JarvisHistoryBucket, List<JarvisConversation>> groupedHistory({
    String query = '',
  }) {
    final now = DateTime.now();
    final map = <JarvisHistoryBucket, List<JarvisConversation>>{
      for (final b in JarvisHistoryBucket.values) b: [],
    };
    for (final c in search(query: query)) {
      if (c.isArchived) continue;
      map[jarvisHistoryBucketFor(c.updatedAt, now)]!.add(c);
    }
    return map;
  }

  /// Fenêtre de contexte pour le backend (derniers tours).
  List<Map<String, String>> contextWindow({int maxMessages = 12}) {
    final visible = messages;
    final slice = visible.length > maxMessages
        ? visible.sublist(visible.length - maxMessages)
        : visible;
    return [
      for (final m in slice)
        if (m.text.trim().isNotEmpty)
          {
            'role': m.role == JarvisMessageRole.user ? 'user' : 'jarvis',
            'content': m.text,
          },
    ];
  }

  JarvisConversation? _findConversation(String id) {
    for (final c in _conversations) {
      if (c.id == id && !c.isInTrash) return c;
    }
    return null;
  }

  JarvisProject? _findProject(String id) {
    for (final p in _projects) {
      if (p.id == id && !p.isInTrash) return p;
    }
    return null;
  }
}
