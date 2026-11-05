/// FUNET-side Status counter façade — display only; calculation rules match
/// Core [ChatStatusCounterAgent] via [StatusStateRepository].
library;

import 'package:funet/core/story/status_state_repository.dart';

abstract final class ChatStatusCounter {
  static StatusStateRepository get repo => StatusStateRepository.instance;

  static int get statusCount => repo.unreadCount;

  static String get display => repo.badgeLabel;

  static bool get hidden => !repo.badgeVisible;

  static List<Map<String, dynamic>> snapshotForCore() => repo.toCoreSnapshot();
}
