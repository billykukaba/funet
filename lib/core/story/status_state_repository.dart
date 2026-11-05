import 'package:flutter/foundation.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';

/// Single source of truth for Chat Statuts viewed / expired / available.
///
/// Shared by FunetStatusStrip, StoryViewerPage, and ChatStatusCounter (FUNET).
/// OMNI Core ChatStatusCounterAgent uses the same rules on snapshots.
class StatusEntry {
  StatusEntry({
    required this.id,
    required this.author,
    required this.avatarUrl,
    required this.imageUrl,
    required this.caption,
    required this.isMine,
    this.viewed = false,
    this.expired = false,
    this.reactionEmoji,
  });

  final String id;
  final String author;
  final String avatarUrl;
  final String imageUrl;
  final String caption;
  final bool isMine;
  bool viewed;
  bool expired;

  /// Une seule réaction emoji par utilisateur / statut (remplace la précédente).
  String? reactionEmoji;

  bool get isUnread => !isMine && !viewed && !expired;

  StoryItem toStoryItem() => StoryItem(
        id: id,
        author: author,
        avatarUrl: avatarUrl,
        imageUrl: imageUrl,
        caption: caption,
      );

  Map<String, dynamic> toCoreSnapshot() => {
        'id': id,
        'author': author,
        'viewed': viewed,
        'expired': expired,
        'is_mine': isMine,
      };
}

/// Local Status state — same user order as FunetStatusStrip.
class StatusStateRepository extends ChangeNotifier {
  StatusStateRepository._() {
    seedFromStrip();
  }

  static final StatusStateRepository instance = StatusStateRepository._();

  final List<StatusEntry> _entries = [];

  /// Same order as the Status strip (self first, then chat contacts).
  static List<UserProfile> statusUsers() {
    final fromChat = ChatMockData.conversations.map((c) => c.user).toList();
    return [
      MockData.currentUser,
      ...fromChat,
    ];
  }

  List<StatusEntry> get entries => List.unmodifiable(_entries);

  List<StoryItem> get stories =>
      _entries.map((e) => e.toStoryItem()).toList(growable: false);

  int get unreadCount => _entries.where((e) => e.isUnread).length;

  List<String> get unreadIds =>
      _entries.where((e) => e.isUnread).map((e) => e.id).toList();

  /// Home Alertes pattern: hide 0, cap at `9+`.
  String get badgeLabel {
    final n = unreadCount;
    if (n <= 0) return '';
    if (n > 9) return '9+';
    return '$n';
  }

  bool get badgeVisible => unreadCount > 0;

  List<Map<String, dynamic>> toCoreSnapshot() =>
      _entries.map((e) => e.toCoreSnapshot()).toList();

  void seedFromStrip({List<UserProfile>? users}) {
    final list = users ?? statusUsers();
    const images = MockDataStories.images;
    _entries
      ..clear()
      ..addAll(List<StatusEntry>.generate(list.length, (i) {
        final user = list[i];
        final mine = i == 0 || user.id == MockData.currentUser.id;
        return StatusEntry(
          id: 'status-${user.id}',
          author: mine ? 'Vous' : user.displayName,
          avatarUrl: user.profilePicture,
          imageUrl: images[i % images.length],
          caption: mine
              ? 'Votre statut'
              : 'Status FUNET · ${user.displayName}',
          isMine: mine,
          viewed: mine,
        );
      }));
    notifyListeners();
  }

  StatusEntry? _find(String statusId) {
    for (final e in _entries) {
      if (e.id == statusId) return e;
    }
    return null;
  }

  void markViewed(String statusId) {
    final entry = _find(statusId);
    if (entry == null || entry.viewed) return;
    entry.viewed = true;
    notifyListeners();
  }

  void markExpired(String statusId) {
    final entry = _find(statusId);
    if (entry == null || entry.expired) return;
    entry.expired = true;
    notifyListeners();
  }

  /// Réaction emoji unique — remplace toute réaction précédente.
  void reactWithEmoji(String statusId, String emoji) {
    final entry = _find(statusId);
    if (entry == null) return;
    if (entry.reactionEmoji == emoji) return;
    entry.reactionEmoji = emoji;
    notifyListeners();
  }

  String? emojiReactionFor(String statusId) => _find(statusId)?.reactionEmoji;

  StatusEntry addIncoming({
    required String authorId,
    required String authorName,
    required String avatarUrl,
    String? imageUrl,
  }) {
    final entry = StatusEntry(
      id: 'status-$authorId-${DateTime.now().millisecondsSinceEpoch}',
      author: authorName,
      avatarUrl: avatarUrl,
      imageUrl: imageUrl ?? MockDataStories.images.first,
      caption: 'Status FUNET · $authorName',
      isMine: false,
      viewed: false,
    );
    if (_entries.isEmpty) {
      _entries.add(entry);
    } else {
      _entries.insert(1, entry);
    }
    notifyListeners();
    return entry;
  }

  void refresh() {
    final previous = {for (final e in _entries) e.id: e};
    seedFromStrip();
    for (final e in _entries) {
      final old = previous[e.id];
      if (old != null) {
        e.viewed = old.viewed;
        e.expired = old.expired;
        e.reactionEmoji = old.reactionEmoji;
      }
    }
    notifyListeners();
  }
}
