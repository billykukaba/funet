import 'package:flutter/foundation.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';

/// Sources de nouveauté — onglets et hubs FUNET.
enum FunetActivityBadge {
  home,
  flow,
  discover,
  chat,
  fusion,
  invitations,
  alerts,
  store,
  profile,
}

/// Badge affiché sur un onglet de la barre principale.
///
/// - [count] > 0 → pastille rouge avec le nombre (ex. « 2 », « 10 », « 99+ »)
/// - sinon [important] → point rouge (événement important sans compteur)
class FunetTabBadgeInfo {
  const FunetTabBadgeInfo({this.count = 0, this.important = false});

  static const empty = FunetTabBadgeInfo();

  final int count;
  final bool important;

  bool get hasCount => count > 0;
  bool get hasDot => !hasCount && important;
  bool get visible => hasCount || important;

  String get label {
    if (count <= 0) return '';
    if (count > 99) return '99+';
    return '$count';
  }
}

/// Store léger (singleton) — compteurs + points importants.
class FunetActivityBadgeStore extends ChangeNotifier {
  FunetActivityBadgeStore._() {
    _seedDemo();
  }

  static final FunetActivityBadgeStore instance = FunetActivityBadgeStore._();

  final Map<FunetActivityBadge, int> _counts = {};
  final Set<FunetActivityBadge> _important = {};

  void _seedDemo() {
    // Home — nouvelles publications.
    setCount(FunetActivityBadge.home, 10);
    // Chat — messages non lus (mock).
    syncChatUnread();
    // Fusion — invitations Fusion non vues.
    syncInvitations();
    // Flow — nouveauté importante (point, sans compteur).
    markImportant(FunetActivityBadge.flow);
    // Alertes Home (sous-barre) — point important si Home sans count.
    // (ignoré tant que Home a un compteur ; utile après clear home)
    markImportant(FunetActivityBadge.alerts);
  }

  int countOf(FunetActivityBadge badge) => _counts[badge] ?? 0;

  bool has(FunetActivityBadge badge) =>
      countOf(badge) > 0 || _important.contains(badge);

  bool isImportant(FunetActivityBadge badge) => _important.contains(badge);

  /// Badge pour l’onglet root (index [FunetRootTabs]).
  FunetTabBadgeInfo forTab(int tabIndex) {
    switch (tabIndex) {
      case 0: // home
        return _infoFor([FunetActivityBadge.home, FunetActivityBadge.alerts]);
      case 1: // flow
        return _infoFor([FunetActivityBadge.flow]);
      case 2: // discover
        return _infoFor([FunetActivityBadge.discover]);
      case 3: // chat
        return _infoFor([FunetActivityBadge.chat]);
      case 4: // fusion — invitations Fusion uniquement (pas les DM)
        return _infoFor([FunetActivityBadge.fusion]);
      case 5: // me
        return _infoFor([FunetActivityBadge.profile, FunetActivityBadge.store]);
      default:
        return FunetTabBadgeInfo.empty;
    }
  }

  /// Compat : true si l’onglet a un badge (nombre ou point).
  bool hasForTab(int tabIndex) => forTab(tabIndex).visible;

  FunetTabBadgeInfo _infoFor(List<FunetActivityBadge> sources) {
    var total = 0;
    var important = false;
    for (final s in sources) {
      total += countOf(s);
      if (_important.contains(s)) important = true;
    }
    if (total > 0) {
      return FunetTabBadgeInfo(count: total, important: false);
    }
    return FunetTabBadgeInfo(count: 0, important: important);
  }

  void setCount(FunetActivityBadge badge, int count) {
    final next = count < 0 ? 0 : count;
    final prev = _counts[badge] ?? 0;
    if (next == 0) {
      if (_counts.remove(badge) != null || prev != 0) notifyListeners();
    } else if (prev != next) {
      _counts[badge] = next;
      // Un compteur remplace le simple point pour cette source.
      _important.remove(badge);
      notifyListeners();
    }
  }

  void mark(FunetActivityBadge badge) {
    // Compat anciennes API : marque un point important si pas déjà de count.
    if (countOf(badge) > 0) return;
    markImportant(badge);
  }

  void markImportant(FunetActivityBadge badge) {
    if (countOf(badge) > 0) return;
    if (_important.add(badge)) notifyListeners();
  }

  void clear(FunetActivityBadge badge) {
    final removedCount = _counts.remove(badge) != null;
    final removedDot = _important.remove(badge);
    if (removedCount || removedDot) notifyListeners();
  }

  void clearForTab(int tabIndex) {
    switch (tabIndex) {
      case 0:
        clear(FunetActivityBadge.home);
        clear(FunetActivityBadge.alerts);
        break;
      case 1:
        clear(FunetActivityBadge.flow);
        break;
      case 2:
        clear(FunetActivityBadge.discover);
        break;
      case 3:
        clear(FunetActivityBadge.chat);
        break;
      case 4:
        clear(FunetActivityBadge.fusion);
        clear(FunetActivityBadge.invitations);
        break;
      case 5:
        clear(FunetActivityBadge.profile);
        clear(FunetActivityBadge.store);
        break;
    }
  }

  /// Sync messages non lus → badge Chat (nombre).
  void syncChatUnread() {
    final total = ChatMockData.conversations.fold<int>(
      0,
      (sum, c) => sum + c.unreadCount,
    );
    setCount(FunetActivityBadge.chat, total);
  }

  /// Sync invitations pending / non lues → badges nombre.
  void syncInvitations() {
    final repo = LocalMessageInvitationRepository.instance;
    final unseenAny = repo.unseenCount('me');
    final unseenFusion =
        repo.unseenCount('me', type: MessageInvitationType.fusion);
    final pendingFusion = repo
        .pendingFor('me')
        .where((i) => i.type == MessageInvitationType.fusion)
        .length;

    setCount(FunetActivityBadge.invitations, unseenAny);
    // Fusion : invitations Fusion non vues, sinon pending Fusion.
    if (unseenFusion > 0) {
      setCount(FunetActivityBadge.fusion, unseenFusion);
    } else if (pendingFusion > 0) {
      setCount(FunetActivityBadge.fusion, pendingFusion);
    } else {
      clear(FunetActivityBadge.fusion);
    }
  }
}
