import 'package:funet/omni/models/omni_models.dart';

/// Prepares FUNET actions for later execution (no UI side effects yet).
class ActionEngine {
  /// Maps intent + text to a prepared action plan (not executed).
  OmniActionPlan prepare(OmniIntent intent, String rawText) {
    if (intent.kind != OmniIntentKind.navigationPrep) {
      return const OmniActionPlan(action: OmniPreparedAction.none);
    }

    final n = rawText.toLowerCase();
    if (n.contains('profil') || n.contains('profile')) {
      return const OmniActionPlan(action: OmniPreparedAction.openProfile);
    }
    if (n.contains('home')) {
      return const OmniActionPlan(action: OmniPreparedAction.openHome);
    }
    if (n.contains('chat')) {
      return const OmniActionPlan(action: OmniPreparedAction.openChat);
    }
    if (n.contains('flow')) {
      return const OmniActionPlan(action: OmniPreparedAction.openFlow);
    }
    if (n.contains('cherche') || n.contains('recherche')) {
      return OmniActionPlan(
        action: OmniPreparedAction.searchUser,
        payload: {'query': rawText},
      );
    }
    return const OmniActionPlan(action: OmniPreparedAction.none);
  }

  /// Future hook: FUNET → execute prepared plan.
  /// Foundation returns false (not wired to navigation yet).
  Future<bool> execute(OmniActionPlan plan) async {
    // Intentionally no-op: wiring to Funet routes comes in a later phase.
    return plan.action != OmniPreparedAction.none;
  }
}
