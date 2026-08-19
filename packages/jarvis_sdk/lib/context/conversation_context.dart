/// Snapshot of the current conversational situation.
class ConversationContext {
  const ConversationContext({
    this.userId,
    this.locale = 'fr',
    this.sessionId,
    this.screenId,
    this.previousAction,
    this.previousTarget,
    this.currentGoal,
    this.lastUtterance,
    this.extras = const {},
  });

  final String? userId;
  final String locale;
  final String? sessionId;
  final String? screenId;

  /// Last executed / prepared command code (e.g. OPEN_CHAT).
  final String? previousAction;

  /// Last FUNET surface (e.g. chat, profile).
  final String? previousTarget;

  /// Short goal label for the active request.
  final String? currentGoal;

  final String? lastUtterance;
  final Map<String, String> extras;

  ConversationContext copyWith({
    String? userId,
    String? locale,
    String? sessionId,
    String? screenId,
    String? previousAction,
    String? previousTarget,
    String? currentGoal,
    String? lastUtterance,
    Map<String, String>? extras,
  }) {
    return ConversationContext(
      userId: userId ?? this.userId,
      locale: locale ?? this.locale,
      sessionId: sessionId ?? this.sessionId,
      screenId: screenId ?? this.screenId,
      previousAction: previousAction ?? this.previousAction,
      previousTarget: previousTarget ?? this.previousTarget,
      currentGoal: currentGoal ?? this.currentGoal,
      lastUtterance: lastUtterance ?? this.lastUtterance,
      extras: extras ?? this.extras,
    );
  }
}

/// Resolved meaning of an utterance given conversation context.
class ResolvedUtterance {
  const ResolvedUtterance({
    required this.rawText,
    required this.normalizedText,
    this.referent,
    this.resolvedGoal,
    this.expandedText,
  });

  final String rawText;
  final String normalizedText;

  /// Entity referenced by pronoun / ellipsis (e.g. chat, profile).
  final String? referent;

  final String? resolvedGoal;

  /// Utterance rewritten with referent filled in when useful.
  final String? expandedText;
}
