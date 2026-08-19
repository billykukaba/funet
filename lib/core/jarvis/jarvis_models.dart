abstract final class JarvisActions {
  static const openHome = 'OPEN_HOME';
  static const openFlow = 'OPEN_FLOW';
  static const openDiscover = 'OPEN_DISCOVER';
  static const openChat = 'OPEN_CHAT';
  static const openFusion = 'OPEN_FUSION';
  static const openMe = 'OPEN_ME';
  static const createPost = 'CREATE_POST';
  static const sendMessage = 'SEND_MESSAGE';
  static const searchUser = 'SEARCH_USER';
  static const goBack = 'GO_BACK';
  static const cancelAction = 'CANCEL_ACTION';
  static const openNotifications = 'OPEN_NOTIFICATIONS';
  static const openSettings = 'OPEN_SETTINGS';
  static const logout = 'LOGOUT';
  static const conversation = 'CONVERSATION';
  static const proposeOpen = 'PROPOSE_OPEN';
  static const openContent = 'OPEN_CONTENT';
  static const openLive = 'OPEN_LIVE';
  static const clarify = 'CLARIFY';
  static const unknown = 'UNKNOWN';
}

class JarvisCommandResponse {
  const JarvisCommandResponse({
    required this.success,
    required this.action,
    required this.message,
    required this.payload,
    this.requiresConfirmation = false,
  });

  factory JarvisCommandResponse.fromJson(Map<String, dynamic> json) {
    return JarvisCommandResponse(
      success: json['success'] == true,
      action: json['action'] as String? ?? JarvisActions.unknown,
      message: json['message'] as String? ?? '',
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      requiresConfirmation: json['requiresConfirmation'] == true ||
          json['requires_confirmation'] == true,
    );
  }

  final bool success;
  final String action;
  final String message;
  final Map<String, dynamic> payload;
  final bool requiresConfirmation;

  /// True when FUNET must run a UI side-effect (navigation, search, …).
  bool get isExecutableCommand =>
      success &&
      action != JarvisActions.unknown &&
      action != JarvisActions.conversation &&
      action != JarvisActions.proposeOpen &&
      action != JarvisActions.clarify;

  /// Core Voice First directives (`payload.voice`) — speak / listen / never silent.
  Map<String, dynamic>? get voiceDirectives {
    final raw = payload['voice'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  bool get shouldSpeak => voiceDirectives?['speak'] != false;

  bool get shouldListenAfter => voiceDirectives?['listenAfter'] != false;
}

/// Creator Intelligence Suite response — recommendations only (never auto-applied).
class JarvisCreatorAssistResponse {
  const JarvisCreatorAssistResponse({
    required this.success,
    required this.message,
    this.suggestions = const [],
    this.hashtags = const [],
    this.titles = const [],
    this.warnings = const [],
    this.scores = const {},
    this.analysis = const {},
    this.appliedStyle,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisCreatorAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    Map<String, double> scoreMap(dynamic raw) {
      if (raw is! Map) return const {};
      return raw.map(
        (k, v) => MapEntry(k.toString(), (v as num?)?.toDouble() ?? 0),
      );
    }

    return JarvisCreatorAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      suggestions: stringList(json['suggestions']),
      hashtags: stringList(json['hashtags']),
      titles: stringList(json['titles']),
      warnings: stringList(json['warnings']),
      scores: scoreMap(json['scores']),
      analysis: Map<String, dynamic>.from(json['analysis'] as Map? ?? {}),
      appliedStyle: json['appliedStyle'] as String?,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final List<String> suggestions;
  final List<String> hashtags;
  final List<String> titles;
  final List<String> warnings;
  final Map<String, double> scores;
  final Map<String, dynamic> analysis;
  final String? appliedStyle;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Fusion Intelligence Suite response — ephemeral by default, never auto-applied.
class JarvisFusionAssistResponse {
  const JarvisFusionAssistResponse({
    required this.success,
    required this.message,
    this.suggestions = const [],
    this.summary,
    this.translations = const [],
    this.warnings = const [],
    this.session = const {},
    this.ephemeral = true,
    this.autoApplied = false,
    this.consentRequired = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisFusionAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisFusionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      suggestions: stringList(json['suggestions']),
      summary: json['summary'] as String?,
      translations: stringList(json['translations']),
      warnings: stringList(json['warnings']),
      session: Map<String, dynamic>.from(json['session'] as Map? ?? {}),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      consentRequired: json['consentRequired'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final List<String> suggestions;
  final String? summary;
  final List<String> translations;
  final List<String> warnings;
  final Map<String, dynamic> session;
  final bool ephemeral;
  final bool autoApplied;
  final bool consentRequired;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Social Intelligence Suite response — public signals only, never auto-applied.
class JarvisSocialAssistResponse {
  const JarvisSocialAssistResponse({
    required this.success,
    required this.message,
    this.suggestions = const [],
    this.topics = const [],
    this.items = const [],
    this.warnings = const [],
    this.explain = const [],
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSocialAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    List<Map<String, dynamic>> itemList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisSocialAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      suggestions: stringList(json['suggestions']),
      topics: stringList(json['topics']),
      items: itemList(json['items']),
      warnings: stringList(json['warnings']),
      explain: stringList(json['explain']),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final List<String> suggestions;
  final List<String> topics;
  final List<Map<String, dynamic>> items;
  final List<String> warnings;
  final List<String> explain;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Vision & Accessibility Suite response — consent-gated, never auto-applied.
class JarvisVisionAssistResponse {
  const JarvisVisionAssistResponse({
    required this.success,
    required this.message,
    this.description,
    this.ocrText,
    this.altText,
    this.captions = const [],
    this.suggestions = const [],
    this.warnings = const [],
    this.explain = const [],
    this.scene = const {},
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisVisionAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisVisionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      description: json['description'] as String?,
      ocrText: json['ocrText'] as String?,
      altText: json['altText'] as String?,
      captions: stringList(json['captions']),
      suggestions: stringList(json['suggestions']),
      warnings: stringList(json['warnings']),
      explain: stringList(json['explain']),
      scene: Map<String, dynamic>.from(json['scene'] as Map? ?? {}),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? description;
  final String? ocrText;
  final String? altText;
  final List<String> captions;
  final List<String> suggestions;
  final List<String> warnings;
  final List<String> explain;
  final Map<String, dynamic> scene;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Goal & Collaboration Engine response — suggestions only, never auto-applied.
class JarvisGoalsAssistResponse {
  const JarvisGoalsAssistResponse({
    required this.success,
    required this.message,
    this.goal = const {},
    this.goals = const [],
    this.steps = const [],
    this.suggestions = const [],
    this.reminders = const [],
    this.warnings = const [],
    this.explain = const [],
    this.progressPercent,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisGoalsAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisGoalsAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      goal: Map<String, dynamic>.from(json['goal'] as Map? ?? {}),
      goals: mapList(json['goals']),
      steps: mapList(json['steps']),
      suggestions: stringList(json['suggestions']),
      reminders: stringList(json['reminders']),
      warnings: stringList(json['warnings']),
      explain: stringList(json['explain']),
      progressPercent: (json['progressPercent'] as num?)?.toDouble(),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final Map<String, dynamic> goal;
  final List<Map<String, dynamic>> goals;
  final List<Map<String, dynamic>> steps;
  final List<String> suggestions;
  final List<String> reminders;
  final List<String> warnings;
  final List<String> explain;
  final double? progressPercent;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Live Multilingual / Polyglot response — never auto-applied.
class JarvisMultilingualAssistResponse {
  const JarvisMultilingualAssistResponse({
    required this.success,
    required this.message,
    this.detectedLocale,
    this.sourceLocale,
    this.targetLocale,
    this.translatedText,
    this.translations = const [],
    this.suggestions = const [],
    this.warnings = const [],
    this.explain = const [],
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisMultilingualAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisMultilingualAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      detectedLocale: json['detectedLocale'] as String?,
      sourceLocale: json['sourceLocale'] as String?,
      targetLocale: json['targetLocale'] as String?,
      translatedText: json['translatedText'] as String?,
      translations: stringList(json['translations']),
      suggestions: stringList(json['suggestions']),
      warnings: stringList(json['warnings']),
      explain: stringList(json['explain']),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? detectedLocale;
  final String? sourceLocale;
  final String? targetLocale;
  final String? translatedText;
  final List<String> translations;
  final List<String> suggestions;
  final List<String> warnings;
  final List<String> explain;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Trust & Safety Engine response — advisory only, never auto-applied.
class JarvisTrustSafetyAssistResponse {
  const JarvisTrustSafetyAssistResponse({
    required this.success,
    required this.message,
    this.riskLevel = 'none',
    this.riskScore = 0,
    this.trustScore,
    this.recommendations = const [],
    this.warnings = const [],
    this.explain = const [],
    this.findings = const [],
    this.requiresConfirmation = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisTrustSafetyAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisTrustSafetyAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      riskLevel: json['riskLevel'] as String? ?? 'none',
      riskScore: (json['riskScore'] as num?)?.toDouble() ?? 0,
      trustScore: (json['trustScore'] as num?)?.toDouble(),
      recommendations: stringList(json['recommendations']),
      warnings: stringList(json['warnings']),
      explain: stringList(json['explain']),
      findings: mapList(json['findings']),
      requiresConfirmation: json['requiresConfirmation'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String riskLevel;
  final double riskScore;
  final double? trustScore;
  final List<String> recommendations;
  final List<String> warnings;
  final List<String> explain;
  final List<Map<String, dynamic>> findings;
  final bool requiresConfirmation;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// AI Representative Mode — proposals / permissions only; never auto-applied.
class JarvisRepresentativeAssistResponse {
  const JarvisRepresentativeAssistResponse({
    required this.success,
    required this.message,
    this.proposal = const {},
    this.permissions = const [],
    this.tasks = const [],
    this.suggestions = const [],
    this.explain = const [],
    this.warnings = const [],
    this.requiresConfirmation = true,
    this.interrupted = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisRepresentativeAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisRepresentativeAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      proposal: Map<String, dynamic>.from(json['proposal'] as Map? ?? {}),
      permissions: mapList(json['permissions']),
      tasks: mapList(json['tasks']),
      suggestions: stringList(json['suggestions']),
      explain: stringList(json['explain']),
      warnings: stringList(json['warnings']),
      requiresConfirmation: json['requiresConfirmation'] != false,
      interrupted: json['interrupted'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final Map<String, dynamic> proposal;
  final List<Map<String, dynamic>> permissions;
  final List<Map<String, dynamic>> tasks;
  final List<String> suggestions;
  final List<String> explain;
  final List<String> warnings;
  final bool requiresConfirmation;
  final bool interrupted;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Advanced Understanding — analysis only; decisions stay in Core Action Engine.
class JarvisUnderstandingAssistResponse {
  const JarvisUnderstandingAssistResponse({
    required this.success,
    required this.message,
    this.originalText = '',
    this.normalizedText = '',
    this.correctedText = '',
    this.confidence,
    this.confidenceLevel = 'high',
    this.intentHints = const [],
    this.corrections = const [],
    this.needsClarification = false,
    this.clarification = '',
    this.contextResolved = false,
    this.action,
    this.requiresConfirmation = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisUnderstandingAssistResponse.fromJson(Map<String, dynamic> json) {
    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisUnderstandingAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      originalText: json['originalText'] as String? ?? '',
      normalizedText: json['normalizedText'] as String? ?? '',
      correctedText: json['correctedText'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String? ?? 'high',
      intentHints: stringList(json['intentHints']),
      corrections: stringList(json['corrections']),
      needsClarification: json['needsClarification'] == true,
      clarification: json['clarification'] as String? ?? '',
      contextResolved: json['contextResolved'] == true,
      action: json['action'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true ||
          json['requires_confirmation'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String originalText;
  final String normalizedText;
  final String correctedText;
  final double? confidence;
  final String confidenceLevel;
  final List<String> intentHints;
  final List<String> corrections;
  final bool needsClarification;
  final String clarification;
  final bool contextResolved;
  final String? action;
  final bool requiresConfirmation;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Intent Understanding — classify goals; Core decides, host executes.
class JarvisIntentAssistResponse {
  const JarvisIntentAssistResponse({
    required this.success,
    required this.message,
    this.intents = const [],
    this.primaryIntent = const {},
    this.plan = const [],
    this.confidence,
    this.confidenceLevel = 'high',
    this.needsClarification = false,
    this.clarification = '',
    this.multiIntent = false,
    this.action,
    this.requiresConfirmation = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisIntentAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisIntentAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      intents: mapList(json['intents']),
      primaryIntent:
          Map<String, dynamic>.from(json['primaryIntent'] as Map? ?? {}),
      plan: mapList(json['plan']),
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String? ?? 'high',
      needsClarification: json['needsClarification'] == true,
      clarification: json['clarification'] as String? ?? '',
      multiIntent: json['multiIntent'] == true,
      action: json['action'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true ||
          json['requires_confirmation'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final List<Map<String, dynamic>> intents;
  final Map<String, dynamic> primaryIntent;
  final List<Map<String, dynamic>> plan;
  final double? confidence;
  final String confidenceLevel;
  final bool needsClarification;
  final String clarification;
  final bool multiIntent;
  final String? action;
  final bool requiresConfirmation;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisCorrectionAssistResponse {
  const JarvisCorrectionAssistResponse({
    required this.success,
    required this.message,
    this.findings = const [],
    this.severity,
    this.status,
    this.suggestions = const [],
    this.needsUserInput = false,
    this.correctedAction,
    this.initialConfidence,
    this.reevaluatedConfidence,
    this.healthy,
    this.modules = const {},
    this.recentErrors = const [],
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisCorrectionAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisCorrectionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      findings: mapList(json['findings']),
      severity: json['severity'] as String?,
      status: json['status'] as String?,
      suggestions: stringList(json['suggestions']),
      needsUserInput: json['needsUserInput'] == true,
      correctedAction: json['correctedAction'] as String?,
      initialConfidence: (json['initialConfidence'] as num?)?.toDouble(),
      reevaluatedConfidence: (json['reevaluatedConfidence'] as num?)?.toDouble(),
      healthy: json['healthy'] as bool?,
      modules: Map<String, dynamic>.from(json['modules'] as Map? ?? {}),
      recentErrors: mapList(json['recentErrors']),
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final List<Map<String, dynamic>> findings;
  final String? severity;
  final String? status;
  final List<String> suggestions;
  final bool needsUserInput;
  final String? correctedAction;
  final double? initialConfidence;
  final double? reevaluatedConfidence;
  final bool? healthy;
  final Map<String, dynamic> modules;
  final List<Map<String, dynamic>> recentErrors;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisDecisionAssistResponse {
  const JarvisDecisionAssistResponse({
    required this.success,
    required this.message,
    this.domain,
    this.options = const [],
    this.recommendation,
    this.option,
    this.choice,
    this.explanation,
    this.pros = const [],
    this.cons = const [],
    this.risks = const [],
    this.confidence,
    this.confidenceLevel,
    this.history = const [],
    this.suggestedAction,
    this.requiresConfirmation = false,
    this.needsUserChoice = true,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisDecisionAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    Map<String, dynamic>? asMap(dynamic raw) {
      if (raw is Map) return Map<String, dynamic>.from(raw);
      return null;
    }

    return JarvisDecisionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      domain: json['domain'] as String?,
      options: mapList(json['options']),
      recommendation: asMap(json['recommendation']),
      option: asMap(json['option']),
      choice: asMap(json['choice']),
      explanation: asMap(json['explanation']),
      pros: stringList(json['pros']),
      cons: stringList(json['cons']),
      risks: stringList(json['risks']),
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String?,
      history: mapList(json['history']),
      suggestedAction: json['suggestedAction'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true ||
          json['requires_confirmation'] == true,
      needsUserChoice: json['needsUserChoice'] != false,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? domain;
  final List<Map<String, dynamic>> options;
  final Map<String, dynamic>? recommendation;
  final Map<String, dynamic>? option;
  final Map<String, dynamic>? choice;
  final Map<String, dynamic>? explanation;
  final List<String> pros;
  final List<String> cons;
  final List<String> risks;
  final double? confidence;
  final String? confidenceLevel;
  final List<Map<String, dynamic>> history;
  final String? suggestedAction;
  final bool requiresConfirmation;
  final bool needsUserChoice;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisPredictionAssistResponse {
  const JarvisPredictionAssistResponse({
    required this.success,
    required this.message,
    this.suggestion,
    this.suggestions = const [],
    this.habits = const [],
    this.habitPrediction,
    this.prepared,
    this.prefs = const {},
    this.confidence,
    this.confidenceLevel,
    this.requiresConfirmation = false,
    this.needsUserChoice = true,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisPredictionAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    Map<String, dynamic>? asMap(dynamic raw) {
      if (raw is Map) return Map<String, dynamic>.from(raw);
      return null;
    }

    return JarvisPredictionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      suggestion: asMap(json['suggestion']),
      suggestions: mapList(json['suggestions']),
      habits: mapList(json['habits']),
      habitPrediction: asMap(json['habitPrediction']),
      prepared: asMap(json['prepared']),
      prefs: Map<String, dynamic>.from(json['prefs'] as Map? ?? {}),
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true,
      needsUserChoice: json['needsUserChoice'] != false,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final Map<String, dynamic>? suggestion;
  final List<Map<String, dynamic>> suggestions;
  final List<Map<String, dynamic>> habits;
  final Map<String, dynamic>? habitPrediction;
  final Map<String, dynamic>? prepared;
  final Map<String, dynamic> prefs;
  final double? confidence;
  final String? confidenceLevel;
  final bool requiresConfirmation;
  final bool needsUserChoice;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisOrchestrateResponse {
  const JarvisOrchestrateResponse({
    required this.success,
    required this.message,
    this.action,
    this.requestId,
    this.sessionId,
    this.plan = const [],
    this.agents = const [],
    this.specialistResults = const {},
    this.confidence,
    this.confidenceLevel,
    this.requiresConfirmation = false,
    this.needsUserChoice = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisOrchestrateResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    List<String> stringList(dynamic raw) {
      if (raw is! List) return const [];
      return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }

    return JarvisOrchestrateResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      action: json['action'] as String?,
      requestId: json['requestId'] as String?,
      sessionId: json['sessionId'] as String?,
      plan: mapList(json['plan']),
      agents: stringList(json['agents']),
      specialistResults:
          Map<String, dynamic>.from(json['specialistResults'] as Map? ?? {}),
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true,
      needsUserChoice: json['needsUserChoice'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? action;
  final String? requestId;
  final String? sessionId;
  final List<Map<String, dynamic>> plan;
  final List<String> agents;
  final Map<String, dynamic> specialistResults;
  final double? confidence;
  final String? confidenceLevel;
  final bool requiresConfirmation;
  final bool needsUserChoice;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisChatResponse {
  const JarvisChatResponse({
    required this.reply,
    this.isUnavailable = false,
  });

  factory JarvisChatResponse.fromJson(Map<String, dynamic> json) {
    return JarvisChatResponse(reply: json['reply'] as String? ?? '');
  }

  final String reply;
  final bool isUnavailable;
}

class JarvisLearningAssistResponse {
  const JarvisLearningAssistResponse({
    required this.success,
    required this.message,
    this.preference,
    this.preferences = const [],
    this.confidence,
    this.confidenceLevel,
    this.requiresConfirmation = false,
    this.needsUserChoice = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisLearningAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    Map<String, dynamic>? asMap(dynamic raw) {
      if (raw is Map) return Map<String, dynamic>.from(raw);
      return null;
    }

    return JarvisLearningAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      preference: asMap(json['preference']),
      preferences: mapList(json['preferences']),
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String?,
      requiresConfirmation: json['requiresConfirmation'] == true,
      needsUserChoice: json['needsUserChoice'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final Map<String, dynamic>? preference;
  final List<Map<String, dynamic>> preferences;
  final double? confidence;
  final String? confidenceLevel;
  final bool requiresConfirmation;
  final bool needsUserChoice;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisSemanticAssistResponse {
  const JarvisSemanticAssistResponse({
    required this.success,
    required this.message,
    this.action,
    this.confidence,
    this.confidenceLevel,
    this.concepts = const [],
    this.relations = const [],
    this.candidates = const [],
    this.needsClarification = false,
    this.clarification = '',
    this.requiresConfirmation = false,
    this.needsUserChoice = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSemanticAssistResponse.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return JarvisSemanticAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      action: json['action'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble(),
      confidenceLevel: json['confidenceLevel'] as String?,
      concepts: mapList(json['concepts']),
      relations: mapList(json['relations']),
      candidates: mapList(json['candidates']),
      needsClarification: json['needsClarification'] == true,
      clarification: json['clarification'] as String? ?? '',
      requiresConfirmation: json['requiresConfirmation'] == true,
      needsUserChoice: json['needsUserChoice'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? action;
  final double? confidence;
  final String? confidenceLevel;
  final List<Map<String, dynamic>> concepts;
  final List<Map<String, dynamic>> relations;
  final List<Map<String, dynamic>> candidates;
  final bool needsClarification;
  final String clarification;
  final bool requiresConfirmation;
  final bool needsUserChoice;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisHealthAssistResponse {
  const JarvisHealthAssistResponse({
    required this.success,
    required this.message,
    this.globalStatus,
    this.funetStatus,
    this.components = const {},
    this.safeMode = false,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisHealthAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisHealthAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      globalStatus: json['globalStatus'] as String?,
      funetStatus: json['funetStatus'] as String?,
      components: Map<String, dynamic>.from(json['components'] as Map? ?? {}),
      safeMode: json['safeMode'] == true,
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final String? globalStatus;
  final String? funetStatus;
  final Map<String, dynamic> components;
  final bool safeMode;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisResilienceAssistResponse {
  const JarvisResilienceAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisResilienceAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisResilienceAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisOptimizeAssistResponse {
  const JarvisOptimizeAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisOptimizeAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisOptimizeAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisUnderstandingFusionResponse {
  const JarvisUnderstandingFusionResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisUnderstandingFusionResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisUnderstandingFusionResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisPredictiveAssistResponse {
  const JarvisPredictiveAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisPredictiveAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisPredictiveAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisWorldModelAssistResponse {
  const JarvisWorldModelAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisWorldModelAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisWorldModelAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisDeepReasoningAssistResponse {
  const JarvisDeepReasoningAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisDeepReasoningAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisDeepReasoningAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisMissionAssistResponse {
  const JarvisMissionAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisMissionAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisMissionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisSituationalAssistResponse {
  const JarvisSituationalAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSituationalAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisSituationalAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisProactiveAssistResponse {
  const JarvisProactiveAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisProactiveAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisProactiveAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisMultimodalAssistResponse {
  const JarvisMultimodalAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisMultimodalAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisMultimodalAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisUserModelAssistResponse {
  const JarvisUserModelAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisUserModelAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisUserModelAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

class JarvisResearchAssistResponse {
  const JarvisResearchAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisResearchAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisResearchAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 36 — Creative Intelligence (host façade only; Core orchestrates).
class JarvisCreativeAssistResponse {
  const JarvisCreativeAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisCreativeAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisCreativeAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 37 — Simulation & Digital Twin (host façade only; Core orchestrates).
class JarvisSimulationAssistResponse {
  const JarvisSimulationAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSimulationAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisSimulationAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 38 — Self-Healing & Reliability (host façade only; Core orchestrates).
class JarvisSelfHealingAssistResponse {
  const JarvisSelfHealingAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSelfHealingAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisSelfHealingAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 39 — Distributed Continuity (host façade only; Core orchestrates).
class JarvisDistributedAssistResponse {
  const JarvisDistributedAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisDistributedAssistResponse.fromJson(Map<String, dynamic> json) {
    return JarvisDistributedAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 40 — Situational Reasoning (host façade only; Core orchestrates).
class JarvisSituationalReasoningAssistResponse {
  const JarvisSituationalReasoningAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisSituationalReasoningAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisSituationalReasoningAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 41 — Causal Reasoning (host façade only; Core orchestrates).
class JarvisCausalReasoningAssistResponse {
  const JarvisCausalReasoningAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisCausalReasoningAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisCausalReasoningAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 42 — Strategic Planning (host façade only; Core orchestrates).
class JarvisStrategicPlanningAssistResponse {
  const JarvisStrategicPlanningAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisStrategicPlanningAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisStrategicPlanningAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 43 — Knowledge Synthesis (host façade only; Core orchestrates).
class JarvisKnowledgeSynthesisAssistResponse {
  const JarvisKnowledgeSynthesisAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisKnowledgeSynthesisAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisKnowledgeSynthesisAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 44 — Knowledge Graph (host façade only; Core orchestrates).
class JarvisKnowledgeGraphAssistResponse {
  const JarvisKnowledgeGraphAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisKnowledgeGraphAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisKnowledgeGraphAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 45 — Anticipation (host façade only; Core orchestrates).
class JarvisAnticipationAssistResponse {
  const JarvisAnticipationAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisAnticipationAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisAnticipationAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 46 — Mission Orchestration (host façade only; Core orchestrates).
class JarvisMissionOrchestrationAssistResponse {
  const JarvisMissionOrchestrationAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisMissionOrchestrationAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisMissionOrchestrationAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 47 — Evolution (host façade only; Core orchestrates).
class JarvisEvolutionAssistResponse {
  const JarvisEvolutionAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisEvolutionAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisEvolutionAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 48 — Universal Research (host façade only; Core orchestrates).
class JarvisUniversalResearchAssistResponse {
  const JarvisUniversalResearchAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisUniversalResearchAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisUniversalResearchAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 49 — Relational Understanding (host façade only; Core orchestrates).
class JarvisRelationalAssistResponse {
  const JarvisRelationalAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisRelationalAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisRelationalAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}

/// Étape 50 — Scenario Simulation (host façade only; Core orchestrates).
class JarvisScenarioSimulationAssistResponse {
  const JarvisScenarioSimulationAssistResponse({
    required this.success,
    required this.message,
    this.ephemeral = true,
    this.autoApplied = false,
    this.latencyMs,
    this.payload = const {},
  });

  factory JarvisScenarioSimulationAssistResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return JarvisScenarioSimulationAssistResponse(
      success: json['success'] != false,
      message: json['message'] as String? ?? '',
      ephemeral: json['ephemeral'] != false,
      autoApplied: json['autoApplied'] == true,
      latencyMs: (json['latencyMs'] as num?)?.toInt(),
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
    );
  }

  final bool success;
  final String message;
  final bool ephemeral;
  final bool autoApplied;
  final int? latencyMs;
  final Map<String, dynamic> payload;
}
