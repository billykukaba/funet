/// Shared models for Jarvis Core (foundation layer).
library;

/// High-level intent categories (foundation — expand later per Tome 5).
enum JarvisIntentKind {
  greeting,
  publicFaq,
  internalDenied,
  navigationPrep,
  unknown,
}

/// Prepared FUNET action (not executed yet in this foundation).
enum JarvisPreparedAction {
  none,
  openHome,
  openChat,
  openFlow,
  openProfile,
  searchUser,
}

/// Snapshot of user/session context for a single request.
class JarvisContext {
  const JarvisContext({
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

  JarvisContext copyWith({
    String? userId,
    String? screenId,
    String? locale,
    String? sessionId,
    Map<String, String>? extras,
  }) {
    return JarvisContext(
      userId: userId ?? this.userId,
      screenId: screenId ?? this.screenId,
      locale: locale ?? this.locale,
      sessionId: sessionId ?? this.sessionId,
      extras: extras ?? this.extras,
    );
  }
}

/// Result of intent analysis.
class JarvisIntent {
  const JarvisIntent({
    required this.kind,
    required this.rawText,
    this.confidence = 1.0,
    this.faqKey,
  });

  final JarvisIntentKind kind;
  final String rawText;
  final double confidence;
  final String? faqKey;
}

/// Prepared action descriptor (execution wired later).
class JarvisActionPlan {
  const JarvisActionPlan({
    required this.action,
    this.payload = const {},
  });

  final JarvisPreparedAction action;
  final Map<String, String> payload;
}

/// Final response from Jarvis Core for one request cycle.
class JarvisCoreResponse {
  const JarvisCoreResponse({
    required this.message,
    required this.intent,
    this.actionPlan = const JarvisActionPlan(action: JarvisPreparedAction.none),
    this.isPublicSafe = true,
  });

  final String message;
  final JarvisIntent intent;
  final JarvisActionPlan actionPlan;

  /// False when the reply is a refusal of internal information.
  final bool isPublicSafe;
}

/// Incoming request to Jarvis Core.
class JarvisRequest {
  const JarvisRequest({
    required this.text,
    this.context = const JarvisContext(),
  });

  final String text;
  final JarvisContext context;
}
