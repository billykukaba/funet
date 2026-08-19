  Future<JarvisTrustSafetyAssistResponse> trustAssist({
    required String userId,
    String text = '',
    String eventType = 'content',
    String mediaType = 'text',
  }) =>
      _postTrust(
        '/v1/jarvis/trust/assist',
        userId: userId,
        text: text,
        eventType: eventType,
        mediaType: mediaType,
      );

  Future<JarvisRepresentativeAssistResponse> _postRepresentative(
    String path, {
    required String userId,
    String action = 'propose',
    String? taskId,
    String? permissionKey,
    String title = '',
    String description = '',
    String question = '',
    String surface = 'me',
    bool autoExecute = false,
    bool userConfirmed = false,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'action': action,
        'taskId': taskId,
        'permissionKey': permissionKey,
        'title': title,
        'description': description,
        'question': question,
        'surface': surface,
        'autoExecute': autoExecute,
        'userConfirmed': userConfirmed,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message:
            'Jarvis AI Representative indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message:
            'Impossible de joindre AI Representative. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativePermissions({
    required String userId,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/permissions',
        userId: userId,
        action: 'permissions',
      );

  Future<JarvisRepresentativeAssistResponse> representativeGrant({
    required String userId,
    required String permissionKey,
    String level = 'propose',
    bool granted = true,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'permissionKey': permissionKey,
        'level': level,
        'granted': granted,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/representative/permissions/grant'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Grant permission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Impossible de joindre AI Representative.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativeRevoke({
    required String userId,
    required String permissionKey,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'permissionKey': permissionKey,
        'level': 'deny',
        'granted': false,
        'consentStore': true,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/representative/permissions/revoke'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Revoke permission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Impossible de joindre AI Representative.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativePropose({
    required String userId,
    String permissionKey = 'draft_reply',
    String title = '',
    String description = '',
    String surface = 'me',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/propose',
        userId: userId,
        action: 'propose',
        permissionKey: permissionKey,
        title: title,
        description: description,
        surface: surface,
      );

  Future<JarvisRepresentativeAssistResponse> representativeDelegate({
    required String userId,
    String permissionKey = 'schedule_reminder',
    String title = '',
    String description = '',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/delegate',
        userId: userId,
        action: 'delegate',
        permissionKey: permissionKey,
        title: title,
        description: description,
      );

  Future<JarvisRepresentativeAssistResponse> representativeRun({
    required String userId,
    String permissionKey = 'open_home',
    String title = '',
    bool autoExecute = false,
    bool userConfirmed = false,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/run',
        userId: userId,
        action: 'run',
        permissionKey: permissionKey,
        title: title,
        autoExecute: autoExecute,
        userConfirmed: userConfirmed,
      );

  Future<JarvisRepresentativeAssistResponse> representativeInterrupt({
    required String userId,
    String? taskId,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/interrupt',
        userId: userId,
        action: 'interrupt',
        taskId: taskId,
      );

  Future<JarvisRepresentativeAssistResponse> representativeExplain({
    required String userId,
    String permissionKey = 'draft_reply',
    String surface = 'me',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/explain',
        userId: userId,
        action: 'explain',
        permissionKey: permissionKey,
        surface: surface,
      );

  Future<JarvisRepresentativeAssistResponse> representativeAssist({
    required String userId,
    String action = 'propose',
    String? permissionKey,
    String title = '',
    String description = '',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/assist',
        userId: userId,
        action: action,
        permissionKey: permissionKey,
        title: title,
        description: description,
      );
}