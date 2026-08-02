import 'package:funet/jarvis/models/jarvis_models.dart';

/// Prepares FUNET actions for later execution (no UI side effects yet).
class ActionEngine {
  /// Maps intent + text to a prepared action plan (not executed).
  JarvisActionPlan prepare(JarvisIntent intent, String rawText) {
    if (intent.kind != JarvisIntentKind.navigationPrep) {
      return const JarvisActionPlan(action: JarvisPreparedAction.none);
    }

    final n = rawText.toLowerCase();
    if (n.contains('profil') || n.contains('profile')) {
      return const JarvisActionPlan(action: JarvisPreparedAction.openProfile);
    }
    if (n.contains('home')) {
      return const JarvisActionPlan(action: JarvisPreparedAction.openHome);
    }
    if (n.contains('chat')) {
      return const JarvisActionPlan(action: JarvisPreparedAction.openChat);
    }
    if (n.contains('flow')) {
      return const JarvisActionPlan(action: JarvisPreparedAction.openFlow);
    }
    if (n.contains('cherche') || n.contains('recherche')) {
      return JarvisActionPlan(
        action: JarvisPreparedAction.searchUser,
        payload: {'query': rawText},
      );
    }
    return const JarvisActionPlan(action: JarvisPreparedAction.none);
  }

  /// Future hook: FUNET → execute prepared plan.
  /// Foundation returns false (not wired to navigation yet).
  Future<bool> execute(JarvisActionPlan plan) async {
    // Intentionally no-op: wiring to Funet routes comes in a later phase.
    return plan.action != JarvisPreparedAction.none;
  }
}
