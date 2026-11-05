/// Session-scoped Fusion automations (FUNET adapter of Core rules).
///
/// Lifecycle mirrors jarvis-core FusionAutomationLifecycle.
/// Does not create a second Automation Engine — rules are local + optional Core sync.
library;

enum FusionAutomationLifecycle {
  created,
  active,
  paused,
  triggered,
  completed,
  cancelled,
  failed,
}

class FusionAutomationRule {
  FusionAutomationRule({
    required this.id,
    required this.trigger,
    required this.action,
    this.parameters = const {},
    this.roomId,
    this.sessionOnly = true,
    this.lifecycle = FusionAutomationLifecycle.active,
    this.requiresConfirmation = false,
    this.sourceUtterance,
  });

  final String id;
  final String trigger;
  final String action;
  final Map<String, Object?> parameters;
  final String? roomId;
  final bool sessionOnly;
  FusionAutomationLifecycle lifecycle;
  final bool requiresConfirmation;
  final String? sourceUtterance;
}

/// In-memory session automation store (FUNET Call lifetime).
class FusionAutomationStore {
  final List<FusionAutomationRule> _rules = [];
  int _seq = 0;

  List<FusionAutomationRule> get rules => List.unmodifiable(_rules);

  FusionAutomationRule? createFromUtterance(String text, {String? roomId}) {
    final n = text.toLowerCase();
    String? trigger;
    String? action;
    Map<String, Object?> params = {};
    var needsConfirm = false;

    if ((n.contains('fin') || n.contains('termin')) &&
        (n.contains('résum') || n.contains('resum') || n.contains('summary'))) {
      trigger = 'FusionEnded';
      action = 'requestSummary';
    } else if ((n.contains('commence') || n.contains('début') || n.contains('debut')) &&
        (n.contains('sous titre') ||
            n.contains('sous-titre') ||
            n.contains('caption'))) {
      trigger = 'FusionStarted';
      action = 'setCaptions';
      params = {'enabled': true};
    } else if ((n.contains('breakout') || n.contains('salle')) &&
        (n.contains('termin') || n.contains('ferm') || n.contains('fin')) &&
        (n.contains('main') || n.contains('ramen'))) {
      trigger = 'RoomClosed';
      action = 'leaveBreakoutToMain';
    }

    if (trigger == null || action == null) return null;

    final rule = FusionAutomationRule(
      id: 'auto_${DateTime.now().millisecondsSinceEpoch}_${_seq++}',
      trigger: trigger,
      action: action,
      parameters: params,
      roomId: roomId,
      requiresConfirmation: needsConfirm,
      sourceUtterance: text,
    );
    _rules.add(rule);
    return rule;
  }

  bool cancel(String id) {
    for (final r in _rules) {
      if (r.id == id) {
        r.lifecycle = FusionAutomationLifecycle.cancelled;
        return true;
      }
    }
    return false;
  }

  /// Returns actions to execute for [event] (room-isolated when rule.roomId set).
  List<FusionAutomationRule> dispatch(String event, {String? roomId}) {
    final out = <FusionAutomationRule>[];
    for (final r in _rules) {
      if (r.lifecycle != FusionAutomationLifecycle.active &&
          r.lifecycle != FusionAutomationLifecycle.created) {
        continue;
      }
      if (r.trigger != event) continue;
      if (r.roomId != null && roomId != null && r.roomId != roomId) continue;
      r.lifecycle = FusionAutomationLifecycle.triggered;
      out.add(r);
    }
    return out;
  }

  void clear() => _rules.clear();
}
