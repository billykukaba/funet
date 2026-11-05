import 'package:flutter/foundation.dart';
import 'package:funet/core/data/home_mock_data.dart';

/// Aide locale affichée à côté des alertes.
///
/// Ce n’est pas une notification sociale et ce n’est pas une réponse
/// produite par le moteur d’OMNI.
class FunetAlertOmniHint {
  const FunetAlertOmniHint({required this.unreadCount});

  final int unreadCount;

  String get message => unreadCount == 0
      ? 'Aide locale. Aucune alerte non lue. Aucune action n’a été exécutée.'
      : 'Aide locale. $unreadCount alerte${unreadCount > 1 ? 's' : ''} '
          'non lue${unreadCount > 1 ? 's' : ''}. '
          'Ce n’est pas une réponse d’OMNI et aucune action n’a été exécutée.';
}

/// Lecture des alertes pour la session UI en cours.
///
/// La liste de démonstration reste [HomeMockData.notifications].
/// Cet objet ne fait que mémoriser les identifiants déjà lus.
/// Rien n’est écrit sur disque ni envoyé à un serveur.
class FunetAlertSession extends ChangeNotifier {
  FunetAlertSession._();

  static final FunetAlertSession instance = FunetAlertSession._();

  final Set<String> _readIds = {};

  bool isRead(FunetNotification notification) =>
      _readIds.contains(notification.stableId);

  /// Première occurrence de chaque [FunetNotification.stableId].
  List<FunetNotification> dedupe(Iterable<FunetNotification> source) {
    final seen = <String>{};
    final out = <FunetNotification>[];
    for (final notification in source) {
      if (seen.add(notification.stableId)) out.add(notification);
    }
    return out;
  }

  int unreadCount(Iterable<FunetNotification> source) {
    final unique = dedupe(source);
    var count = 0;
    for (final notification in unique) {
      if (!_readIds.contains(notification.stableId)) count++;
    }
    return count;
  }

  /// Marque une alerte présente dans [source]. Un second appel ne change rien.
  /// Un identifiant absent est ignoré.
  bool markRead(String stableId, Iterable<FunetNotification> source) {
    final known = dedupe(source).any((n) => n.stableId == stableId);
    if (!known) return false;
    final added = _readIds.add(stableId);
    if (added) notifyListeners();
    return true;
  }

  FunetAlertOmniHint hintFor(Iterable<FunetNotification> source) =>
      FunetAlertOmniHint(unreadCount: unreadCount(source));

  @visibleForTesting
  void clearForTests() {
    _readIds.clear();
    notifyListeners();
  }
}
