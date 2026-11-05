/// Shared models for Omni Core (foundation layer).
library;

/// High-level intent categories (foundation — expand later per Tome 5).
enum OmniIntentKind {
  greeting,
  publicFaq,
  internalDenied,
  navigationPrep,
  unknown,
}

/// Prepared FUNET action (not executed yet in this foundation).
enum OmniPreparedAction {
  none,
  openHome,
  openChat,
  openFlow,
  openProfile,
  searchUser,
}

/// Snapshot of user/session context for a single request.
class OmniContext {
  const OmniContext({
    this.userId,
    this.screenId,
    this.locale = 'fr',
    this.sessionId,
    this.extras = const {},
  });

  final String? userId;
  final String? screenId;
  final String locale;
  final String? sessionId;
  final Map<String, String> extras;

  OmniContext copyWith({
    String? userId,
    String? screenId,
    String? locale,
    String? sessionId,
    Map<String, String>? extras,
  }) {
    return OmniContext(
      userId: userId ?? this.userId,
      screenId: screenId ?? this.screenId,
      locale: locale ?? this.locale,
      sessionId: sessionId ?? this.sessionId,
      extras: extras ?? this.extras,
    );
  }
}

/// Result of intent analysis.
class OmniIntent {
  const OmniIntent({
    required this.kind,
    required this.rawText,
    this.confidence = 1.0,
    this.faqKey,
  });

  final OmniIntentKind kind;
  final String rawText;
  final double confidence;
  final String? faqKey;
}

/// Prepared action descriptor (execution wired later).
class OmniActionPlan {
  const OmniActionPlan({
    required this.action,
    this.payload = const {},
  });

  final OmniPreparedAction action;
  final Map<String, String> payload;
}

/// Final response from Omni Core for one request cycle.
class OmniCoreResponse {
  const OmniCoreResponse({
    required this.message,
    required this.intent,
    this.actionPlan = const OmniActionPlan(action: OmniPreparedAction.none),
    this.isPublicSafe = true,
  });

  final String message;
  final OmniIntent intent;
  final OmniActionPlan actionPlan;

  /// False when the reply is a refusal of internal information.
  final bool isPublicSafe;
}

/// Incoming request to Omni Core.
class OmniRequest {
  const OmniRequest({
    required this.text,
    this.context = const OmniContext(),
  });

  final String text;
  final OmniContext context;
}
