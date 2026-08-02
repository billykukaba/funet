abstract final class JarvisActions {
  static const openHome = 'OPEN_HOME';
  static const openFlow = 'OPEN_FLOW';
  static const openDiscover = 'OPEN_DISCOVER';
  static const openChat = 'OPEN_CHAT';
  static const openFusion = 'OPEN_FUSION';
  static const openMe = 'OPEN_ME';
  static const createPost = 'CREATE_POST';
  static const searchUser = 'SEARCH_USER';
  static const conversation = 'CONVERSATION';
  static const proposeOpen = 'PROPOSE_OPEN';
  static const openContent = 'OPEN_CONTENT';
  static const openLive = 'OPEN_LIVE';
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

  bool get isExecutableCommand =>
      success &&
      action != JarvisActions.unknown &&
      action != JarvisActions.conversation &&
      action != JarvisActions.proposeOpen;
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
