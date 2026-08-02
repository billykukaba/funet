/// Temporary conversation snapshot — session only, never durable storage.
class ConversationState {
  ConversationState({
    this.topic,
    this.lastAction,
    this.currentGoal,
    this.lastEntity,
    this.lastEntityKind,
    this.lastAssistantMessage,
    this.turnCount = 0,
  });

  String? topic;
  String? lastAction;
  String? currentGoal;

  /// e.g. friend display name / user handle from prior turn.
  String? lastEntity;
  String? lastEntityKind;
  String? lastAssistantMessage;
  int turnCount;

  ConversationState copy() {
    return ConversationState(
      topic: topic,
      lastAction: lastAction,
      currentGoal: currentGoal,
      lastEntity: lastEntity,
      lastEntityKind: lastEntityKind,
      lastAssistantMessage: lastAssistantMessage,
      turnCount: turnCount,
    );
  }

  void clear() {
    topic = null;
    lastAction = null;
    currentGoal = null;
    lastEntity = null;
    lastEntityKind = null;
    lastAssistantMessage = null;
    turnCount = 0;
  }

  Map<String, String> toExtras() {
    return {
      if (topic != null) 'conv_topic': topic!,
      if (lastAction != null) 'conv_last_action': lastAction!,
      if (currentGoal != null) 'conv_goal': currentGoal!,
      if (lastEntity != null) 'conv_entity': lastEntity!,
      if (lastEntityKind != null) 'conv_entity_kind': lastEntityKind!,
    };
  }
}
