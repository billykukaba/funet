  Future<void> _load() async {
    final uid = MockData.currentUser.id;
    final client = JarvisClient();
    // Seed a private demo goal with consent, then fetch suggestions.
    await client.goalsUpsert(
      userId: uid,
      title: 'Publier sur FUNET cette semaine',
      description: 'Objectif créateur — sous mon contrôle.',
      consentStore: true,
      steps: const [
        {'id': 's1', 'title': 'Choisir le sujet', 'done': true},
        {'id': 's2', 'title': 'Préparer le média', 'done': false},
        {'id': 's3', 'title': 'Publier', 'done': false},
      ],
    );
    final suggest = await client.goalsSuggest(userId: uid);
    if (!mounted) return;
    setState(() {
      _response = suggest;
      _loading = false;
    });
  }

  Future<JarvisAnticipationAssistResponse> _postAnticipation(
    String path, {
    required String userId,
    String text = '',
    bool deep = false,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'deep': deep,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisAnticipationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisAnticipationAssistResponse(
        success: false,
        message: 'Anticipation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisAnticipationAssistResponse(
        success: false,
        message: 'Impossible de joindre Anticipation. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCommandResponse> _postAssistant({
    required String path,
    required String userId,
    required String text,
    required String source,
    Map<String, dynamic>? context,
    String? sessionId,
    String? locale,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Je n\'ai rien entendu, réessaie.',
        payload: {},
      );
    }

    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': trimmed,
        'source': source,
      };
      if (context != null) {
        body['context'] = context;
      }
      if (sessionId != null && sessionId.isNotEmpty) {
        body['sessionId'] = sessionId;
      }
      if (locale != null && locale.isNotEmpty) {
        body['locale'] = locale;
      }

      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Impossible de joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisCausalReasoningAssistResponse> _postCausalReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? action,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (action != null) 'action': action,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCausalReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCausalReasoningAssistResponse(
        success: false,
        message: 'Causal reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCausalReasoningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Causal Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCorrectionAssistResponse> _postCorrection(
    String path, {
    required String userId,
    String text = '',
    String kind = 'general',
    String? actionId,
    bool? success,
    String? errorCode,
    String? detail,
    double? confidence,
    String? expected,
    String? actual,
    Map<String, dynamic> params = const {},
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'kind': kind,
        if (actionId != null) 'actionId': actionId,
        if (success != null) 'success': success,
        if (errorCode != null) 'errorCode': errorCode,
        if (detail != null) 'detail': detail,
        if (confidence != null) 'confidence': confidence,
        if (expected != null) 'expected': expected,
        if (actual != null) 'actual': actual,
        'params': params,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCorrectionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCorrectionAssistResponse(
        success: false,
        message: 'Correction failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCorrectionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Self Correction. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisCreativeAssistResponse> _postCreative(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? draftId,
    String? variantId,
    String? jobId,
    Map<String, dynamic>? image,
    Map<String, dynamic>? funetState,
    bool explicitPublish = false,
    int? count,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (draftId != null) 'draftId': draftId,
        if (variantId != null) 'variantId': variantId,
        if (jobId != null) 'jobId': jobId,
        if (image != null) 'image': image,
        if (funetState != null) 'funetState': funetState,
        'explicitPublish': explicitPublish,
        if (count != null) 'count': count,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCreativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCreativeAssistResponse(
        success: false,
        message: 'Creative failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCreativeAssistResponse(
        success: false,
        message:
            'Impossible de joindre Creative Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCreatorAssistResponse> _postCreator(
    String path, {
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'surface': surface,
        if (style != null && style.isNotEmpty) 'style': style,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCreatorAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCreatorAssistResponse(
        success: false,
        message: 'Jarvis Creator indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCreatorAssistResponse(
        success: false,
        message:
            'Impossible de joindre Creator Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisDecisionAssistResponse> _postDecision(
    String path, {
    required String userId,
    String text = '',
    String? optionId,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (optionId != null) 'optionId': optionId,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDecisionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDecisionAssistResponse(
        success: false,
        message: 'Decision failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDecisionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Decision Assistant. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisDeepReasoningAssistResponse> _postDeepReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (depth != null && depth.isNotEmpty) 'depth': depth,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDeepReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDeepReasoningAssistResponse(
        success: false,
        message: 'Deep reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDeepReasoningAssistResponse(
        success: false,
        message: 'Impossible de joindre Deep Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisDistributedAssistResponse> _postDistributed(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? sessionId,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (sessionId != null) 'sessionId': sessionId,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDistributedAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDistributedAssistResponse(
        success: false,
        message: 'Distributed failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDistributedAssistResponse(
        success: false,
        message:
            'Impossible de joindre Distributed Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisEvolutionAssistResponse> _postEvolution(
    String path, {
    required String userId,
    String text = '',
    String capability = 'action',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'capability': capability,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisEvolutionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisEvolutionAssistResponse(
        success: false,
        message: 'Evolution failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisEvolutionAssistResponse(
        success: false,
        message: 'Impossible de joindre Evolution. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisFusionAssistResponse> _postFusion(
    String path, {
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
    String question = '',
    String transcriptSnippet = '',
    List<String> highlights = const [],
    String surface = 'fusion',
    String? targetLocale,
    bool consentPersist = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'sessionId': sessionId,
        'mode': mode,
        'phase': phase,
        'participants': participants,
        'durationSeconds': durationSeconds,
        'question': question,
        'transcriptSnippet': transcriptSnippet,
        'highlights': highlights,
        'surface': surface,
        'consentPersist': consentPersist,
        'context': context ?? <String, dynamic>{},
        if (targetLocale != null) 'targetLocale': targetLocale,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisFusionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisFusionAssistResponse(
        success: false,
        message: 'Jarvis Fusion indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisFusionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Fusion Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisGoalsAssistResponse> _postGoals(
    String path, {
    required String userId,
    String? goalId,
    String? runId,
    String title = '',
    String description = '',
    String question = '',
    String status = 'active',
    String priority = 'medium',
    double? progress,
    List<Map<String, dynamic>> steps = const [],
    List<Map<String, dynamic>> participants = const [],
    String visibility = 'private',
    String surface = 'me',
    bool consentStore = false,
    bool confirm = false,
    bool confirmReplan = false,
    bool forceFail = false,
    bool force = false,
    Map<String, dynamic>? hostResult,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        if (goalId != null) 'goalId': goalId,
        if (runId != null) 'runId': runId,
        'title': title,
        'description': description,
        'question': question,
        'status': status,
        'priority': priority,
        if (progress != null) 'progress': progress,
        'steps': steps,
        'participants': participants,
        'visibility': visibility,
        'surface': surface,
        'consentStore': consentStore,
        'confirm': confirm,
        'confirmReplan': confirmReplan,
        'forceFail': forceFail,
        'force': force,
        if (hostResult != null) 'hostResult': hostResult,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisGoalsAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisGoalsAssistResponse(
        success: false,
        message: 'Jarvis Goals indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisGoalsAssistResponse(
        success: false,
        message:
            'Impossible de joindre Goal & Collaboration. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisHealthAssistResponse> _postHealth(
    String path, {
    required String userId,
    String text = '',
    String? component,
    String? action,
    String? status,
    String? operation,
    double? latencyMs,
    String? hostApiVersion,
    bool developer = false,
    String reason = 'incomprehensible',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (component != null) 'component': component,
        if (action != null) 'action': action,
        if (status != null) 'status': status,
        if (operation != null) 'operation': operation,
        if (latencyMs != null) 'latencyMs': latencyMs,
        if (hostApiVersion != null) 'hostApiVersion': hostApiVersion,
        'developer': developer,
        'reason': reason,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisHealthAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisHealthAssistResponse(
        success: false,
        message: 'Health failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisHealthAssistResponse(
        success: false,
        message:
            'Impossible de joindre System Health. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisIntentAssistResponse> _postIntent(
    String path, {
    required String userId,
    String text = '',
    String source = 'funet_voice',
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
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
        return JarvisIntentAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisIntentAssistResponse(
        success: false,
        message: 'Jarvis Intent indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisIntentAssistResponse(
        success: false,
        message:
            'Impossible de joindre Intent. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisKnowledgeGraphAssistResponse> _postKnowledgeGraph(
    String path, {
    required String userId,
    String text = '',
    String scope = 'PRIVATE',
    String? focus,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (focus != null) 'focus': focus,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisKnowledgeGraphAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisKnowledgeGraphAssistResponse(
        success: false,
        message: 'Knowledge graph failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisKnowledgeGraphAssistResponse(
        success: false,
        message:
            'Impossible de joindre Knowledge Graph. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> _postKnowledgeSynthesis(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    bool offline = false,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'offline': offline,
        if (depth != null) 'depth': depth,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisKnowledgeSynthesisAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisKnowledgeSynthesisAssistResponse(
        success: false,
        message: 'Knowledge synthesis failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisKnowledgeSynthesisAssistResponse(
        success: false,
        message:
            'Impossible de joindre Knowledge Synthesis. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisLearningAssistResponse> _postLearning(
    String path, {
    required String userId,
    String text = '',
    String? key,
    Object? value,
    String signal = '',
    String category = 'preference',
    String? entryId,
    String? prefKey,
    String? suggestionId,
    String? choice,
    String? goalType,
    bool? accepted,
    bool temporary = false,
    int? ttlSeconds,
    List<String> agentsUsed = const [],
    bool success = true,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (key != null) 'key': key,
        if (value != null) 'value': value,
        'signal': signal,
        'category': category,
        if (entryId != null) 'entryId': entryId,
        if (prefKey != null) 'prefKey': prefKey,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (choice != null) 'choice': choice,
        if (goalType != null) 'goalType': goalType,
        if (accepted != null) 'accepted': accepted,
        'temporary': temporary,
        if (ttlSeconds != null) 'ttlSeconds': ttlSeconds,
        'agentsUsed': agentsUsed,
        'success': success,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisLearningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisLearningAssistResponse(
        success: false,
        message: 'Learning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisLearningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Adaptive Learning. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisMissionAssistResponse> _postMission(
    String path, {
    required String userId,
    String text = '',
    String? missionId,
    String scope = 'private',
    bool approved = false,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'approved': approved,
        if (missionId != null && missionId.isNotEmpty) 'missionId': missionId,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMissionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMissionAssistResponse(
        success: false,
        message: 'Mission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMissionAssistResponse(
        success: false,
        message: 'Impossible de joindre Mission Execution. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisMissionOrchestrationAssistResponse> _postMissionOrchestration(
    String path, {
    required String userId,
    String text = '',
    String? orchestrationId,
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'approved': approved,
        if (orchestrationId != null) 'orchestrationId': orchestrationId,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMissionOrchestrationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMissionOrchestrationAssistResponse(
        success: false,
        message: 'Mission orchestration failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMissionOrchestrationAssistResponse(
        success: false,
        message: 'Impossible de joindre Mission Orchestration. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisMultilingualAssistResponse> _postMultilingual(
    String path, {
    required String userId,
    String text = '',
    String? sourceLocale,
    String targetLocale = 'en',
    String surface = 'chat',
    String? sessionId,
    bool polyglot = false,
    bool voiceHint = false,
    bool consentPersistTranslation = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'targetLocale': targetLocale,
        'surface': surface,
        'polyglot': polyglot,
        'voiceHint': voiceHint,
        'consentPersistTranslation': consentPersistTranslation,
        'context': <String, dynamic>{},
        if (sourceLocale != null) 'sourceLocale': sourceLocale,
        if (sessionId != null) 'sessionId': sessionId,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMultilingualAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMultilingualAssistResponse(
        success: false,
        message: 'Jarvis Multilingual indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMultilingualAssistResponse(
        success: false,
        message:
            'Impossible de joindre Live Multilingual. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisMultimodalAssistResponse> _postMultimodal(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> image = const {},
    Map<String, dynamic> audio = const {},
    Map<String, dynamic> video = const {},
    Map<String, dynamic> screen = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (image.isNotEmpty) 'image': image,
        if (audio.isNotEmpty) 'audio': audio,
        if (video.isNotEmpty) 'video': video,
        if (screen.isNotEmpty) 'screen': screen,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMultimodalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMultimodalAssistResponse(
        success: false,
        message: 'Multimodal failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMultimodalAssistResponse(
        success: false,
        message:
            'Impossible de joindre Multimodal Perception. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisOptimizeAssistResponse> _postOptimize(
    String path, {
    required String userId,
    String text = '',
    String capability = 'intent',
    String profile = 'BALANCED',
    String quality = 'Normal',
    bool privacyLocal = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'capability': capability,
        'profile': profile,
        'quality': quality,
        'privacyLocal': privacyLocal,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisOptimizeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisOptimizeAssistResponse(
        success: false,
        message: 'Optimize failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisOptimizeAssistResponse(
        success: false,
        message:
            'Impossible de joindre Resource Optimization. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisOrchestrateResponse> _postOrchestrate(
    String path, {
    required String userId,
    String text = '',
    String? sessionId,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (sessionId != null) 'sessionId': sessionId,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisOrchestrateResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisOrchestrateResponse(
        success: false,
        message: 'Orchestrate failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisOrchestrateResponse(
        success: false,
        message:
            'Impossible de joindre l\'orchestrateur. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisPredictionAssistResponse> _postPrediction(
    String path, {
    required String userId,
    String text = '',
    String? lastAction,
    String? screen,
    String? suggestionId,
    String? actionHint,
    bool? accepted,
    bool? enabled,
    String? frequency,
    bool? quiet,
    bool force = false,
    String? activity,
    String? action,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (lastAction != null) 'lastAction': lastAction,
        if (screen != null) 'screen': screen,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (actionHint != null) 'actionHint': actionHint,
        if (accepted != null) 'accepted': accepted,
        if (enabled != null) 'enabled': enabled,
        if (frequency != null) 'frequency': frequency,
        if (quiet != null) 'quiet': quiet,
        'force': force,
        if (activity != null) 'activity': activity,
        if (action != null) 'action': action,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictionAssistResponse(
        success: false,
        message: 'Prediction failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Command Prediction. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisPredictiveAssistResponse> _postPredictive(
    String path, {
    required String userId,
    String text = '',
    String? screen,
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool force = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (screen != null) 'screen': screen,
        if (context.isNotEmpty) 'context': context,
        if (funetState.isNotEmpty) 'funetState': funetState,
        'force': force,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictiveAssistResponse(
        success: false,
        message: 'Predictive failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictiveAssistResponse(
        success: false,
        message:
            'Impossible de joindre Predictive Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisProactiveAssistResponse> _postProactive(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> event = const {},
    List<dynamic> events = const [],
    Map<String, dynamic> prefs = const {},
    String? decisionId,
    String feedback = '',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (event.isNotEmpty) 'event': event,
        if (events.isNotEmpty) 'events': events,
        if (prefs.isNotEmpty) 'prefs': prefs,
        if (decisionId != null) 'decisionId': decisionId,
        if (feedback.isNotEmpty) 'feedback': feedback,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisProactiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisProactiveAssistResponse(
        success: false,
        message: 'Proactive failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisProactiveAssistResponse(
        success: false,
        message:
            'Impossible de joindre Proactive Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisRelationalAssistResponse> _postRelational(
    String path, {
    required String userId,
    String text = '',
    String? fromId,
    String? toId,
    String? relationType,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (fromId != null) 'fromId': fromId,
        if (toId != null) 'toId': toId,
        if (relationType != null) 'relationType': relationType,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRelationalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRelationalAssistResponse(
        success: false,
        message: 'Relational understanding failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRelationalAssistResponse(
        success: false,
        message:
            'Impossible de joindre Relational Understanding. Vérifiez JARVIS.',
      );
    }
  }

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

  Future<JarvisResearchAssistResponse> _postResearch(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    bool offline = false,
    bool allowWeb = true,
    bool force = false,
    List<dynamic> sources = const [],
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'offline': offline,
        'allowWeb': allowWeb,
        'force': force,
        if (sources.isNotEmpty) 'sources': sources,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisResearchAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisResearchAssistResponse(
        success: false,
        message: 'Research failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisResearchAssistResponse(
        success: false,
        message:
            'Impossible de joindre Research Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisResilienceAssistResponse> _postResilience(
    String path, {
    required String userId,
    String text = '',
    String? component,
    String? dependency,
    String? operation,
    String? operationId,
    String? action,
    String? event,
    bool allowExternal = false,
    bool consentExternal = false,
    Map<String, dynamic> hostState = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (component != null) 'component': component,
        if (dependency != null) 'dependency': dependency,
        if (operation != null) 'operation': operation,
        if (operationId != null) 'operationId': operationId,
        if (action != null) 'action': action,
        if (event != null) 'event': event,
        'allowExternal': allowExternal,
        'consentExternal': consentExternal,
        if (hostState.isNotEmpty) 'hostState': hostState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisResilienceAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisResilienceAssistResponse(
        success: false,
        message: 'Resilience failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisResilienceAssistResponse(
        success: false,
        message:
            'Impossible de joindre Resilience. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisScenarioSimulationAssistResponse> _postScenarioSimulation(
    String path, {
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (funetState != null) 'funetState': funetState,
        if (preferences != null) 'preferences': preferences,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisScenarioSimulationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisScenarioSimulationAssistResponse(
        success: false,
        message: 'Scenario simulation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisScenarioSimulationAssistResponse(
        success: false,
        message:
            'Impossible de joindre Scenario Simulation. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSelfHealingAssistResponse> _postSelfHealing(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    int? port,
    double? freePct,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (port != null) 'port': port,
        if (freePct != null) 'freePct': freePct,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSelfHealingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSelfHealingAssistResponse(
        success: false,
        message: 'Self-healing failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSelfHealingAssistResponse(
        success: false,
        message:
            'Impossible de joindre Self-Healing Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSemanticAssistResponse> _postSemantic(
    String path, {
    required String userId,
    String text = '',
    String? conceptId,
    String locale = 'fr',
    int limit = 5,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (conceptId != null) 'conceptId': conceptId,
        'locale': locale,
        'limit': limit,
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
        return JarvisSemanticAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSemanticAssistResponse(
        success: false,
        message: 'Semantic failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSemanticAssistResponse(
        success: false,
        message:
            'Impossible de joindre Semantic Knowledge. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisSimulationAssistResponse> _postSimulation(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? runId,
    Map<String, dynamic>? funetState,
    bool explicitExecute = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (runId != null) 'runId': runId,
        if (funetState != null) 'funetState': funetState,
        'explicitExecute': explicitExecute,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSimulationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSimulationAssistResponse(
        success: false,
        message: 'Simulation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSimulationAssistResponse(
        success: false,
        message:
            'Impossible de joindre Simulation Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSituationalAssistResponse> _postSituational(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String window = 'immediate',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> event = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'window': window,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (event.isNotEmpty) 'event': event,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSituationalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSituationalAssistResponse(
        success: false,
        message: 'Situational failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSituationalAssistResponse(
        success: false,
        message: 'Impossible de joindre Situational Awareness. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSituationalReasoningAssistResponse> _postSituationalReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSituationalReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSituationalReasoningAssistResponse(
        success: false,
        message: 'Situational reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSituationalReasoningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Situational Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSocialAssistResponse> _postSocial(
    String path, {
    required String userId,
    String question = '',
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
    List<Map<String, dynamic>> notificationHints = const [],
    bool consentPersonalize = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'question': question,
        'surface': surface,
        'interests': interests,
        'recentTopics': recentTopics,
        'publicSignals': publicSignals,
        'notificationHints': notificationHints,
        'consentPersonalize': consentPersonalize,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSocialAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSocialAssistResponse(
        success: false,
        message: 'Jarvis Social indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSocialAssistResponse(
        success: false,
        message:
            'Impossible de joindre Social Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisStrategicPlanningAssistResponse> _postStrategicPlanning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    bool force = false,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'force': force,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisStrategicPlanningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisStrategicPlanningAssistResponse(
        success: false,
        message: 'Strategic planning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisStrategicPlanningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Strategic Planning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisTrustSafetyAssistResponse> _postTrust(
    String path, {
    required String userId,
    String text = '',
    String eventType = 'content',
    String surface = 'post',
    String mediaType = 'text',
    List<String> mediaHints = const [],
    List<Map<String, dynamic>> signals = const [],
    bool consentAnalyze = true,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'eventType': eventType,
        'surface': surface,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'signals': signals,
        'consentAnalyze': consentAnalyze,
        'context': <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisTrustSafetyAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisTrustSafetyAssistResponse(
        success: false,
        message: 'Jarvis Trust & Safety indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisTrustSafetyAssistResponse(
        success: false,
        message:
            'Impossible de joindre Trust & Safety. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisUnderstandingAssistResponse> _postUnderstanding(
    String path, {
    required String userId,
    String text = '',
    String source = 'funet_voice',
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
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
        return JarvisUnderstandingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingAssistResponse(
        success: false,
        message:
            'Jarvis Understanding indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingAssistResponse(
        success: false,
        message:
            'Impossible de joindre Understanding. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisUnderstandingFusionResponse> _postUnderstandingFusion(
    String path, {
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool explain = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (context.isNotEmpty) 'context': context,
        if (funetState.isNotEmpty) 'funetState': funetState,
        'explain': explain,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUnderstandingFusionResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingFusionResponse(
        success: false,
        message: 'Understanding fusion failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingFusionResponse(
        success: false,
        message:
            'Impossible de joindre Understanding Fusion. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisUniversalResearchAssistResponse> _postUniversalResearch(
    String path, {
    required String userId,
    String text = '',
    bool offline = false,
    List<Map<String, dynamic>>? sources,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'offline': offline,
        if (sources != null) 'sources': sources,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUniversalResearchAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUniversalResearchAssistResponse(
        success: false,
        message: 'Universal research failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUniversalResearchAssistResponse(
        success: false,
        message: 'Impossible de joindre Universal Research. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisUserModelAssistResponse> _postUserModel(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    String? key,
    Object? value,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (key != null) 'key': key,
        if (value != null) 'value': value,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUserModelAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUserModelAssistResponse(
        success: false,
        message: 'UserModel failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUserModelAssistResponse(
        success: false,
        message: 'Impossible de joindre User Modeling. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisVisionAssistResponse> _postVision(
    String path, {
    required String userId,
    String question = '',
    String surface = 'post',
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
    bool accessibilityMode = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'question': question,
        'surface': surface,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'consentAnalyze': consentAnalyze,
        'accessibilityMode': accessibilityMode,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisVisionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisVisionAssistResponse(
        success: false,
        message: 'Jarvis Vision indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisVisionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Vision & Accessibility. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisWorldModelAssistResponse> _postWorldModel(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisWorldModelAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisWorldModelAssistResponse(
        success: false,
        message: 'World model failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisWorldModelAssistResponse(
        success: false,
        message: 'Impossible de joindre World Model. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisChatResponse> _sendChatPath({
    required String path,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return const JarvisChatResponse(
          reply: 'Écris un message pour commencer.');
    }

    try {
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': trimmed,
              'context': context,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisChatResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisChatResponse(
        reply: 'Jarvis est momentanément indisponible.',
        isUnavailable: true,
      );
    } catch (_) {
      return const JarvisChatResponse(
        reply: 'Jarvis est momentanément indisponible.',
        isUnavailable: true,
      );
    }
  }

  Future<void> _showJarvisAssist() async {
    final draftText = _textController.text.trim();
    final mediaType = _draft.attachments.isEmpty
        ? 'text'
        : (_draft.attachments.any((a) => a.kind == ComposerAttachmentKind.video)
            ? 'video'
            : 'image');
    final mediaHints = _draft.attachments
        .map((a) => a.name ?? a.kind.name)
        .where((n) => n.trim().isNotEmpty)
        .toList();
    final hasMedia = _draft.attachments.isNotEmpty;

    await showFunetBottomSheet<void>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          child: FutureBuilder<_JarvisComposerBundle>(
            future: () async {
              final creator = await JarvisClient().creatorPublishAssist(
                userId: MockData.currentUser.id,
                text: draftText,
                mediaType: mediaType == 'text' ? 'text' : mediaType,
                mediaHints: mediaHints,
                surface: 'post',
              );
              JarvisVisionAssistResponse? vision;
              if (hasMedia) {
                vision = await JarvisClient().visionAccessibility(
                  userId: MockData.currentUser.id,
                  mediaType: mediaType,
                  mediaHints: mediaHints,
                  consentAnalyze: true,
                );
              }
              return _JarvisComposerBundle(creator: creator, vision: vision);
            }(),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: FunetLoader()),
                );
              }
              final data = snap.data;
              if (data == null || !data.creator.success) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Text(
                    data?.creator.message ??
                        'Jarvis Creator indisponible. Vérifiez le serveur.',
                  ),
                );
              }
              return _CreatorAssistPanel(
                response: data.creator,
                vision: data.vision,
                onApply: (value) {
                  Navigator.of(ctx).pop();
                  _textController.text = value;
                  _textController.selection = TextSelection.collapsed(
                    offset: value.length,
                  );
                  setState(() {
                    _draft = _draft.copyWith(text: value);
                    _expanded = true;
                  });
                  JarvisClient().reportCreatorFeedback(
                    userId: MockData.currentUser.id,
                    kind: 'caption',
                    accepted: true,
                    suggestion: value,
                    style: data.creator.appliedStyle,
                  );
                },
                onIgnore: () {
                  Navigator.of(ctx).pop();
                  JarvisClient().reportCreatorFeedback(
                    userId: MockData.currentUser.id,
                    kind: 'caption',
                    accepted: false,
                  );
                },
                onAppendHashtags: (tags) {
                  final base = _textController.text.trimRight();
                  final merged =
                      base.isEmpty ? tags.join(' ') : '$base\n${tags.join(' ')}';
                  Navigator.of(ctx).pop();
                  _textController.text = merged;
                  setState(() {
                    _draft = _draft.copyWith(text: merged);
                    _expanded = true;
                  });
                  JarvisClient().reportCreatorFeedback(
                    userId: MockData.currentUser.id,
                    kind: 'hashtag',
                    accepted: true,
                    suggestion: tags.join(' '),
                  );
                },
                onApplyAltText: (alt) {
                  final base = _textController.text.trimRight();
                  final merged = base.isEmpty ? alt : '$base\n$alt';
                  Navigator.of(ctx).pop();
                  _textController.text = merged;
                  setState(() {
                    _draft = _draft.copyWith(text: merged);
                    _expanded = true;
                  });
                  JarvisClient().reportVisionFeedback(
                    userId: MockData.currentUser.id,
                    kind: 'alt_text',
                    accepted: true,
                    suggestion: alt,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showJarvisFusionAssist() async {
    final elapsed = DateTime.now().difference(_startedAt).inSeconds;
    final participants = [
      for (var i = 0; i < _participants.length; i++)
        {
          'displayName': _participants[i],
          'role': i == 0 ? 'host' : 'participant',
        },
    ];
    final client = JarvisClient();
    await showFunetBottomSheet<void>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          child: FutureBuilder<List<Object?>>(
            future: Future.wait([
              client.fusionAssist(
                userId: MockData.currentUser.id,
                question: 'Hey Jarvis, qui est présent ?',
                mode: _mode == FusionMode.video ? 'video' : 'audio',
                phase: 'live',
                participants: participants,
                durationSeconds: elapsed,
              ),
              client.multilingualTranslate(
                userId: MockData.currentUser.id,
                text: 'Bonjour tout le monde, bienvenue en Fusion.',
                targetLocale: 'en',
                surface: 'fusion',
              ),
            ]),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final list = snap.data ?? const [];
              final fusion = list.isNotEmpty ? list[0] as JarvisFusionAssistResponse? : null;
              final ml = list.length > 1
                  ? list[1] as JarvisMultilingualAssistResponse?
                  : null;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Jarvis Fusion',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(fusion?.message ?? 'Indisponible'),
                    if (fusion != null)
                      for (final s in fusion.suggestions.take(3))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(s, style: const TextStyle(fontSize: 13)),
                        ),
                    if (ml != null && ml.success) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Traduction live',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ml.translatedText ?? ml.message,
                        style: const TextStyle(fontSize: 13),
                      ),
                      Text(
                        '${ml.detectedLocale ?? '?'} → ${ml.targetLocale ?? '?'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: FunetColorRoles.secondaryText,
                        ),
                      ),
                    ],
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Fermer'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<JarvisAnticipationAssistResponse> anticipationAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.anticipationAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisAnticipationAssistResponse> anticipationPredict({
    required String userId,
    String text = '',
    bool deep = false,
    Map<String, dynamic>? funetState,
  }) {
    return _api.anticipationPredict(
      userId: userId,
      text: text,
      deep: deep,
      funetState: funetState,
    );
  }

  Future<JarvisAnticipationAssistResponse> anticipationRisks({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.anticipationRisks(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisAnticipationAssistResponse> anticipationStatus({
    required String userId,
  }) {
    return _api.anticipationStatus(userId: userId);
  }

  Future<JarvisCausalReasoningAssistResponse> causalReasoningAnalyze({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.causalReasoningAnalyze(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisCausalReasoningAssistResponse> causalReasoningAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
  }) {
    return _api.causalReasoningAssist(
      userId: userId,
      text: text,
      options: options,
    );
  }

  Future<JarvisCausalReasoningAssistResponse> causalReasoningStatus({
    required String userId,
  }) {
    return _api.causalReasoningStatus(userId: userId);
  }

  Future<JarvisCausalReasoningAssistResponse> causalReasoningWhatIf({
    required String userId,
    String text = '',
    String? action,
  }) {
    return _api.causalReasoningWhatIf(
      userId: userId,
      text: text,
      action: action,
    );
  }

  Future<JarvisCorrectionAssistResponse> correctionAssist({
    required String userId,
    required String text,
    String kind = 'general',
    Map<String, dynamic> context = const {},
  }) {
    return _api.correctionAssist(
      userId: userId,
      text: text,
      kind: kind,
      context: context,
    );
  }

  Future<JarvisCorrectionAssistResponse> correctionDetect({
    required String userId,
    String text = '',
    String kind = 'general',
    String? actionId,
    bool? success,
    String? errorCode,
    double? confidence,
  }) {
    return _api.correctionDetect(
      userId: userId,
      text: text,
      kind: kind,
      actionId: actionId,
      success: success,
      errorCode: errorCode,
      confidence: confidence,
    );
  }

  Future<JarvisCorrectionAssistResponse> correctionDiagnose({
    required String userId,
  }) {
    return _api.correctionDiagnose(userId: userId);
  }

  Future<JarvisCorrectionAssistResponse> correctionFeedback({
    required String userId,
    required String text,
    bool consentStore = false,
  }) {
    return _api.correctionFeedback(
      userId: userId,
      text: text,
      consentStore: consentStore,
    );
  }

  Future<JarvisCorrectionAssistResponse> correctionRecover({
    required String userId,
    required String actionId,
    String? errorCode,
    String? detail,
  }) {
    return _api.correctionRecover(
      userId: userId,
      actionId: actionId,
      errorCode: errorCode,
      detail: detail,
    );
  }

  Future<JarvisCreativeAssistResponse> creativeAssist({
    required String userId,
    String text = '',
  }) {
    return _api.creativeAssist(userId: userId, text: text);
  }

  Future<JarvisCreativeAssistResponse> creativeGenerate({
    required String userId,
    String text = '',
  }) {
    return _api.creativeGenerate(userId: userId, text: text);
  }

  Future<JarvisCreativeAssistResponse> creativeStatus({
    required String userId,
  }) {
    return _api.creativeStatus(userId: userId);
  }

  Future<JarvisCreativeAssistResponse> creativeVariants({
    required String userId,
    String text = '',
    int count = 3,
  }) {
    return _api.creativeVariants(userId: userId, text: text, count: count);
  }

  Future<JarvisCreatorAssistResponse> creatorCaption({
    required String userId,
    required String text,
    String? style,
  }) {
    return _api.creatorCaption(userId: userId, text: text, style: style);
  }

  Future<bool> creatorFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? style,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/creator/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              if (style != null) 'style': style,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisCreatorAssistResponse> creatorHashtags({
    required String userId,
    required String text,
  }) {
    return _api.creatorHashtags(userId: userId, text: text);
  }

  Future<JarvisCreatorAssistResponse> creatorPublishAssist({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) {
    return _api.creatorPublishAssist(
      userId: userId,
      text: text,
      mediaType: mediaType,
      mediaHints: mediaHints,
      surface: surface,
      style: style,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.decisionAssist(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionChoose({
    required String userId,
    required String optionId,
    String text = '',
    bool consentStore = false,
    Map<String, dynamic> context = const {},
  }) {
    return _api.decisionChoose(
      userId: userId,
      optionId: optionId,
      text: text,
      consentStore: consentStore,
      context: context,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionExplain({
    required String userId,
    required String text,
    String? optionId,
    Map<String, dynamic> context = const {},
  }) {
    return _api.decisionExplain(
      userId: userId,
      text: text,
      optionId: optionId,
      context: context,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionFeedback({
    required String userId,
    required String text,
    bool consentStore = false,
  }) {
    return _api.decisionFeedback(
      userId: userId,
      text: text,
      consentStore: consentStore,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionOptions({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.decisionOptions(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisDecisionAssistResponse> decisionRecommend({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.decisionRecommend(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningAssist({
    required String userId,
    String text = '',
  }) {
    return _api.deepReasoningAssist(userId: userId, text: text);
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningReason({
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.deepReasoningReason(
      userId: userId,
      text: text,
      scope: scope,
      depth: depth,
      context: context,
      funetState: funetState,
    );
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningStatus({
    required String userId,
  }) {
    return _api.deepReasoningStatus(userId: userId);
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningWhatIf({
    required String userId,
    String text = '',
  }) {
    return _api.deepReasoningWhatIf(userId: userId, text: text);
  }

  Future<bool> deleteMemory({required String userId}) async {
    try {
      final response = await http
          .delete(_uri('/v1/jarvis/memory/$userId'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisDistributedAssistResponse> distributedAssist({
    required String userId,
    String text = '',
  }) {
    return _api.distributedAssist(userId: userId, text: text);
  }

  Future<JarvisDistributedAssistResponse> distributedContinuity({
    required String userId,
    String text = '',
    String? sessionId,
    Map<String, dynamic>? funetState,
  }) {
    return _api.distributedContinuity(
      userId: userId,
      text: text,
      sessionId: sessionId,
      funetState: funetState,
    );
  }

  Future<JarvisDistributedAssistResponse> distributedReconnect({
    required String userId,
    String? sessionId,
  }) {
    return _api.distributedReconnect(userId: userId, sessionId: sessionId);
  }

  Future<JarvisDistributedAssistResponse> distributedStatus({
    required String userId,
  }) {
    return _api.distributedStatus(userId: userId);
  }

  Future<JarvisEvolutionAssistResponse> evolutionAssist({
    required String userId,
    String text = '',
    String capability = 'action',
  }) {
    return _api.evolutionAssist(
      userId: userId,
      text: text,
      capability: capability,
    );
  }

  Future<JarvisEvolutionAssistResponse> evolutionPropose({
    required String userId,
    String text = '',
    String capability = 'action',
  }) {
    return _api.evolutionPropose(
      userId: userId,
      text: text,
      capability: capability,
    );
  }

  Future<JarvisEvolutionAssistResponse> evolutionReport({
    required String userId,
  }) {
    return _api.evolutionReport(userId: userId);
  }

  Future<JarvisEvolutionAssistResponse> evolutionStatus({
    required String userId,
  }) {
    return _api.evolutionStatus(userId: userId);
  }

  Future<JarvisDigestSnapshot> fetchDigest({String? userId}) async {
    final uid = (userId == null || userId.isEmpty) ? 'funet_guest' : userId;
    final reco = await _client.socialRecommend(
      userId: uid,
      surface: 'home',
      interests: const ['funet', 'tech'],
      recentTopics: const ['Flow', '#FUNET'],
      publicSignals: const [
        {'kind': 'topic', 'label': '#FUNET', 'score': 0.9},
        {'kind': 'content', 'label': 'Flow court', 'score': 0.8},
      ],
    );
    if (!reco.success || reco.items.isEmpty) {
      return const LocalJarvisDigestProvider().fetchDigest(userId: userId);
    }
    final items = reco.items.take(3).map((raw) {
      final id = raw['id']?.toString() ?? 's';
      final title = raw['label']?.toString() ?? 'Suggestion';
      final reason = raw['reason']?.toString();
      return JarvisDigestItem(
        id: id,
        title: title,
        subtitle: reason,
        deepLinkHint: 'open_home_feed',
      );
    }).toList();
    return JarvisDigestSnapshot(
      greeting: 'Bonjour.',
      summaryLine: reco.message.isNotEmpty
          ? reco.message
          : 'Suggestions sociales personnalisées (signaux publics).',
      items: items,
      generatedAt: DateTime.now(),
      enabled: true,
    );
  }

  Future<bool> forgetMemoryItem({
    required String userId,
    required String itemId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/$userId/forget'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'itemId': itemId}),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisFusionAssistResponse> fusionAssist({
    required String userId,
    required String question,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
  }) {
    return _api.fusionAssist(
      userId: userId,
      question: question,
      sessionId: sessionId,
      mode: mode,
      phase: phase,
      participants: participants,
      durationSeconds: durationSeconds,
    );
  }

  Future<JarvisFusionAssistResponse> fusionCollaborate({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    String question = '',
  }) {
    return _api.fusionCollaborate(
      userId: userId,
      sessionId: sessionId,
      mode: mode,
      phase: phase,
      participants: participants,
      question: question,
    );
  }

  Future<JarvisFusionAssistResponse> fusionSessionAnalyze({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
  }) {
    return _api.fusionSessionAnalyze(
      userId: userId,
      sessionId: sessionId,
      mode: mode,
      phase: phase,
      participants: participants,
      durationSeconds: durationSeconds,
    );
  }

  Future<JarvisFusionAssistResponse> fusionSummary({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
    bool consentPersist = false,
  }) {
    return _api.fusionSummary(
      userId: userId,
      sessionId: sessionId,
      mode: mode,
      participants: participants,
      durationSeconds: durationSeconds,
      consentPersist: consentPersist,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsAssist({
    required String userId,
    required String question,
    String? goalId,
  }) {
    return _api.goalsAssist(
      userId: userId,
      question: question,
      goalId: goalId,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsConflicts({required String userId}) {
    return _api.goalsConflicts(userId: userId);
  }

  Future<JarvisGoalsAssistResponse> goalsDelete({
    required String userId,
    required String goalId,
  }) {
    return _api.goalsDelete(userId: userId, goalId: goalId);
  }

  Future<bool> goalsFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? goalId,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/goals/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              if (goalId != null) 'goalId': goalId,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisGoalsAssistResponse> goalsList({required String userId}) {
    return _api.goalsList(userId: userId);
  }

  Future<JarvisGoalsAssistResponse> goalsPlan({
    required String userId,
    required String title,
    String description = '',
  }) {
    return _api.goalsPlan(
      userId: userId,
      title: title,
      description: description,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsProgress({
    required String userId,
    String? goalId,
  }) {
    return _api.goalsProgress(userId: userId, goalId: goalId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunAdvance({
    required String userId,
    String? runId,
    bool confirm = false,
    bool forceFail = false,
    Map<String, dynamic>? hostResult,
  }) {
    return _api.goalsRunAdvance(
      userId: userId,
      runId: runId,
      confirm: confirm,
      forceFail: forceFail,
      hostResult: hostResult,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsRunInterrupt({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunInterrupt(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunPause({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunPause(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunRecover({
    required String userId,
    String? runId,
    bool confirmReplan = false,
  }) {
    return _api.goalsRunRecover(
      userId: userId,
      runId: runId,
      confirmReplan: confirmReplan,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsRunResume({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunResume(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunStart({
    required String userId,
    required String title,
    String description = '',
    List<Map<String, dynamic>> steps = const [],
    bool force = false,
    Map<String, dynamic>? context,
  }) {
    return _api.goalsRunStart(
      userId: userId,
      title: title,
      description: description,
      steps: steps,
      force: force,
      context: context,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsRunStatus({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunStatus(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsSuggest({required String userId}) {
    return _api.goalsSuggest(userId: userId);
  }

  Future<JarvisGoalsAssistResponse> goalsUnderstand({
    required String userId,
    required String title,
    String description = '',
    Map<String, dynamic>? context,
  }) {
    return _api.goalsUnderstand(
      userId: userId,
      title: title,
      description: description,
      context: context,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsUpsert({
    required String userId,
    String? goalId,
    required String title,
    String description = '',
    String priority = 'medium',
    List<Map<String, dynamic>> steps = const [],
    String visibility = 'private',
    bool consentStore = true,
  }) {
    return _api.goalsUpsert(
      userId: userId,
      goalId: goalId,
      title: title,
      description: description,
      priority: priority,
      steps: steps,
      visibility: visibility,
      consentStore: consentStore,
    );
  }

  Future<JarvisGoalsAssistResponse> goalsValidate({
    required String userId,
    String title = '',
    String description = '',
    List<Map<String, dynamic>> steps = const [],
  }) {
    return _api.goalsValidate(
      userId: userId,
      title: title,
      description: description,
      steps: steps,
    );
  }

  Future<JarvisHealthAssistResponse> healthAssist({
    required String userId,
    String text = '',
  }) {
    return _api.healthAssist(userId: userId, text: text);
  }

  Future<JarvisHealthAssistResponse> healthExplain({
    required String userId,
    bool developer = false,
  }) {
    return _api.healthExplain(userId: userId, developer: developer);
  }

  Future<JarvisHealthAssistResponse> healthFunet({
    required String userId,
    String? status,
    double? latencyMs,
  }) {
    return _api.healthFunet(
      userId: userId,
      status: status,
      latencyMs: latencyMs,
    );
  }

  Future<JarvisHealthAssistResponse> healthHeartbeat({
    required String userId,
  }) {
    return _api.healthHeartbeat(userId: userId);
  }

  Future<JarvisHealthAssistResponse> healthStatus({
    required String userId,
  }) {
    return _api.healthStatus(userId: userId);
  }

  Future<JarvisIntentAssistResponse> intentAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.intentAssist(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisIntentAssistResponse> intentClassify({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.intentClassify(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisIntentAssistResponse> intentLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'alias': alias,
        'target': target,
        'consentStore': consentStore,
        'text': '',
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/intent/learn'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisIntentAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisIntentAssistResponse(
        success: false,
        message: 'Intent learn failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisIntentAssistResponse(
        success: false,
        message: 'Impossible de joindre Intent.',
      );
    }
  }

  Future<JarvisIntentAssistResponse> intentResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.intentResolve(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.knowledgeGraphAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphContext({
    required String userId,
    String? focus,
    Map<String, dynamic>? funetState,
  }) {
    return _api.knowledgeGraphContext(
      userId: userId,
      focus: focus,
      funetState: funetState,
    );
  }

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphQuery({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.knowledgeGraphQuery(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphStatus({
    required String userId,
  }) {
    return _api.knowledgeGraphStatus(userId: userId);
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
  }) {
    return _api.knowledgeSynthesisAssist(
      userId: userId,
      text: text,
      options: options,
    );
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisRecommend({
    required String userId,
    String text = '',
  }) {
    return _api.knowledgeSynthesisRecommend(userId: userId, text: text);
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisStatus({
    required String userId,
  }) {
    return _api.knowledgeSynthesisStatus(userId: userId);
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisSynthesize({
    required String userId,
    String text = '',
    String? depth,
    bool offline = false,
  }) {
    return _api.knowledgeSynthesisSynthesize(
      userId: userId,
      text: text,
      depth: depth,
      offline: offline,
    );
  }

  Future<JarvisLearningAssistResponse> learningApply({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.learningApply(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisLearningAssistResponse> learningAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) {
    return _api.learningAssist(
      userId: userId,
      text: text,
      context: context,
      consentStore: consentStore,
    );
  }

  Future<JarvisLearningAssistResponse> learningConflicts({
    required String userId,
  }) {
    return _api.learningConflicts(userId: userId);
  }

  Future<JarvisLearningAssistResponse> learningExplain({
    required String userId,
    String? entryId,
  }) {
    return _api.learningExplain(userId: userId, entryId: entryId);
  }

  Future<JarvisLearningAssistResponse> learningExplicit({
    required String userId,
    required String text,
    bool consentStore = true,
    bool temporary = false,
    Map<String, dynamic> context = const {},
  }) {
    return _api.learningExplicit(
      userId: userId,
      text: text,
      consentStore: consentStore,
      temporary: temporary,
      context: context,
    );
  }

  Future<JarvisLearningAssistResponse> learningForget({
    required String userId,
    String? entryId,
    String? prefKey,
    bool consentStore = true,
  }) {
    return _api.learningForget(
      userId: userId,
      entryId: entryId,
      prefKey: prefKey,
      consentStore: consentStore,
    );
  }

  Future<JarvisLearningAssistResponse> learningList({
    required String userId,
  }) {
    return _api.learningList(userId: userId);
  }

  Future<JarvisMissionAssistResponse> missionAssist({
    required String userId,
    String text = '',
    String? missionId,
  }) {
    return _api.missionAssist(
      userId: userId,
      text: text,
      missionId: missionId,
    );
  }

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationAssist({
    required String userId,
    String text = '',
    String? orchestrationId,
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) {
    return _api.missionOrchestrationAssist(
      userId: userId,
      text: text,
      orchestrationId: orchestrationId,
      approved: approved,
      funetState: funetState,
    );
  }

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationCreate({
    required String userId,
    String text = '',
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) {
    return _api.missionOrchestrationCreate(
      userId: userId,
      text: text,
      approved: approved,
      funetState: funetState,
    );
  }

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationProgress({
    required String userId,
    required String orchestrationId,
  }) {
    return _api.missionOrchestrationProgress(
      userId: userId,
      orchestrationId: orchestrationId,
    );
  }

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationStatus({
    required String userId,
  }) {
    return _api.missionOrchestrationStatus(userId: userId);
  }

  Future<JarvisMissionAssistResponse> missionProgress({
    required String userId,
    required String missionId,
  }) {
    return _api.missionProgress(userId: userId, missionId: missionId);
  }

  Future<JarvisMissionAssistResponse> missionStart({
    required String userId,
    String text = '',
    String? missionId,
    bool approved = false,
    Map<String, dynamic> context = const {},
  }) {
    return _api.missionStart(
      userId: userId,
      text: text,
      missionId: missionId,
      approved: approved,
      context: context,
    );
  }

  Future<JarvisMissionAssistResponse> missionStatus({
    required String userId,
  }) {
    return _api.missionStatus(userId: userId);
  }

  Future<JarvisMultilingualAssistResponse> multilingualAssist({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String surface = 'chat',
  }) {
    return _api.multilingualAssist(
      userId: userId,
      text: text,
      targetLocale: targetLocale,
      surface: surface,
    );
  }

  Future<JarvisMultilingualAssistResponse> multilingualDetect({
    required String userId,
    required String text,
  }) {
    return _api.multilingualDetect(userId: userId, text: text);
  }

  Future<JarvisMultilingualAssistResponse> multilingualPolyglot({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String? sessionId,
  }) {
    return _api.multilingualPolyglot(
      userId: userId,
      text: text,
      targetLocale: targetLocale,
      sessionId: sessionId,
    );
  }

  Future<JarvisMultilingualAssistResponse> multilingualTranslate({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String? sourceLocale,
    String surface = 'chat',
  }) {
    return _api.multilingualTranslate(
      userId: userId,
      text: text,
      targetLocale: targetLocale,
      sourceLocale: sourceLocale,
      surface: surface,
    );
  }

  Future<JarvisMultilingualAssistResponse> multilingualVoice({
    required String userId,
    required String text,
    String targetLocale = 'en',
  }) {
    return _api.multilingualVoice(
      userId: userId,
      text: text,
      targetLocale: targetLocale,
    );
  }

  Future<JarvisMultimodalAssistResponse> multimodalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.multimodalAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisOptimizeAssistResponse> optimizeAssist({
    required String userId,
    String text = '',
  }) {
    return _api.optimizeAssist(userId: userId, text: text);
  }

  Future<JarvisOptimizeAssistResponse> optimizeReport({
    required String userId,
  }) {
    return _api.optimizeReport(userId: userId);
  }

  Future<JarvisOptimizeAssistResponse> optimizeRoute({
    required String userId,
    String text = '',
    String capability = 'intent',
    String quality = 'Normal',
    bool privacyLocal = false,
  }) {
    return _api.optimizeRoute(
      userId: userId,
      text: text,
      capability: capability,
      quality: quality,
      privacyLocal: privacyLocal,
    );
  }

  Future<JarvisOptimizeAssistResponse> optimizeStatus({
    required String userId,
  }) {
    return _api.optimizeStatus(userId: userId);
  }

  Future<JarvisOrchestrateResponse> orchestrateAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String? sessionId,
  }) {
    return _api.orchestrateAssist(
      userId: userId,
      text: text,
      context: context,
      sessionId: sessionId,
    );
  }

  Future<JarvisOrchestrateResponse> orchestratePlan({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.orchestratePlan(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisOrchestrateResponse> orchestrateRun({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String? sessionId,
  }) {
    return _api.orchestrateRun(
      userId: userId,
      text: text,
      context: context,
      sessionId: sessionId,
    );
  }

  Future<JarvisOrchestrateResponse> orchestrateStatus({
    required String userId,
  }) {
    return _api.orchestrateStatus(userId: userId);
  }

  Future<bool> ping() async {
    final v1 = await _api.pingPath('/v1/jarvis/status');
    if (v1) return true;
    return _api.pingHealth();
  }

  Future<bool> pingPath(String path) async {
    try {
      final response =
          await http.get(_uri(path)).timeout(const Duration(seconds: 3));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> postMemoryEvent({
    required String userId,
    required String eventType,
    String? screen,
    String? action,
    String? topic,
    Map<String, dynamic>? payload,
  }) async {
    try {
      final body = <String, dynamic>{
        'eventType': eventType,
        if (screen != null) 'screen': screen,
        if (action != null) 'action': action,
        if (topic != null) 'topic': topic,
        'payload': payload ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/$userId/event'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisPredictionAssistResponse> predictionAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) {
    return _api.predictionAssist(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisPredictionAssistResponse> predictionFeedback({
    required String userId,
    required String suggestionId,
    required bool accepted,
    bool consentStore = false,
  }) {
    return _api.predictionFeedback(
      userId: userId,
      suggestionId: suggestionId,
      accepted: accepted,
      consentStore: consentStore,
    );
  }

  Future<JarvisPredictionAssistResponse> predictionHabits({
    required String userId,
  }) {
    return _api.predictionHabits(userId: userId);
  }

  Future<JarvisPredictionAssistResponse> predictionPredict({
    required String userId,
    String? lastAction,
    String? screen,
    Map<String, dynamic> context = const {},
    bool force = false,
  }) {
    return _api.predictionPredict(
      userId: userId,
      lastAction: lastAction,
      screen: screen,
      context: context,
      force: force,
    );
  }

  Future<JarvisPredictionAssistResponse> predictionPrefs({
    required String userId,
    bool? enabled,
    String? frequency,
    bool? quiet,
    bool consentStore = false,
  }) {
    return _api.predictionPrefs(
      userId: userId,
      enabled: enabled,
      frequency: frequency,
      quiet: quiet,
      consentStore: consentStore,
    );
  }

  Future<JarvisPredictionAssistResponse> predictionPrepare({
    required String userId,
    String? suggestionId,
    String? actionHint,
    Map<String, dynamic> context = const {},
  }) {
    return _api.predictionPrepare(
      userId: userId,
      suggestionId: suggestionId,
      actionHint: actionHint,
      context: context,
    );
  }

  Future<JarvisPredictiveAssistResponse> predictiveAssist({
    required String userId,
    String text = '',
    String? screen,
  }) {
    return _api.predictiveAssist(
      userId: userId,
      text: text,
      screen: screen,
    );
  }

  Future<JarvisPredictiveAssistResponse> predictiveFeedback({
    required String userId,
    String? suggestionId,
    bool? accepted,
    bool ignored = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (accepted != null) 'accepted': accepted,
        'ignored': ignored,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/predictive/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictiveAssistResponse(
        success: false,
        message: 'Predictive feedback failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictiveAssistResponse(
        success: false,
        message: 'Impossible de joindre Predictive Intelligence.',
      );
    }
  }

  Future<JarvisPredictiveAssistResponse> predictivePredict({
    required String userId,
    String? screen,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool force = false,
  }) {
    return _api.predictivePredict(
      userId: userId,
      screen: screen,
      text: text,
      context: context,
      funetState: funetState,
      force: force,
    );
  }

  Future<JarvisPredictiveAssistResponse> predictiveStatus({
    required String userId,
  }) {
    return _api.predictiveStatus(userId: userId);
  }

  Future<JarvisProactiveAssistResponse> proactiveAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.proactiveAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisProactiveAssistResponse> proactiveDigest({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.proactiveDigest(userId: userId, funetState: funetState);
  }

  Future<JarvisProactiveAssistResponse> proactiveEvaluate({
    required String userId,
    Map<String, dynamic> event = const {},
    List<dynamic> events = const [],
    Map<String, dynamic> funetState = const {},
    String scope = 'private',
  }) {
    return _api.proactiveEvaluate(
      userId: userId,
      event: event,
      events: events,
      funetState: funetState,
      scope: scope,
    );
  }

  Future<JarvisProactiveAssistResponse> proactiveStatus({
    required String userId,
  }) {
    return _api.proactiveStatus(userId: userId);
  }

  Future<JarvisRelationalAssistResponse> relationalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.relationalAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisRelationalAssistResponse> relationalQuery({
    required String userId,
    String text = '',
  }) {
    return _api.relationalQuery(userId: userId, text: text);
  }

  Future<JarvisRelationalAssistResponse> relationalStatus({
    required String userId,
  }) {
    return _api.relationalStatus(userId: userId);
  }

  Future<JarvisRelationalAssistResponse> relationalUnderstand({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.relationalUnderstand(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisCommandResponse> reportActionResult({
    required String userId,
    required String actionId,
    required bool success,
    String? errorCode,
    String? detail,
    Map<String, dynamic>? payload,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'actionId': actionId,
        'success': success,
        if (errorCode != null) 'errorCode': errorCode,
        if (detail != null) 'detail': detail,
        'payload': payload ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/actions/result'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.clarify,
        message:
            'L\'action a échoué. Vous pouvez reformuler ou réessayer.',
        payload: {},
      );
    } catch (_) {
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.clarify,
        message:
            'L\'action a échoué. Vous pouvez reformuler ou réessayer.',
        payload: {},
      );
    }
  }

  Future<bool> reportCreatorFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? style,
  }) {
    return _api.creatorFeedback(
      userId: userId,
      kind: kind,
      accepted: accepted,
      suggestion: suggestion,
      style: style,
    );
  }

  Future<bool> reportGoalsFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? goalId,
    bool consentPersonalize = false,
  }) {
    return _api.goalsFeedback(
      userId: userId,
      kind: kind,
      accepted: accepted,
      suggestion: suggestion,
      goalId: goalId,
      consentPersonalize: consentPersonalize,
    );
  }

  Future<bool> reportMemoryEvent({
    required String userId,
    required String eventType,
    String? screen,
    String? action,
    String? topic,
    Map<String, dynamic>? payload,
  }) {
    return _api.postMemoryEvent(
      userId: userId,
      eventType: eventType,
      screen: screen,
      action: action,
      topic: topic,
      payload: payload,
    );
  }

  Future<bool> reportSocialFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? topic,
    bool consentPersonalize = false,
  }) {
    return _api.socialFeedback(
      userId: userId,
      kind: kind,
      accepted: accepted,
      topic: topic,
      consentPersonalize: consentPersonalize,
    );
  }

  Future<bool> reportVisionFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    bool consentPersonalize = false,
  }) {
    return _api.visionFeedback(
      userId: userId,
      kind: kind,
      accepted: accepted,
      suggestion: suggestion,
      consentPersonalize: consentPersonalize,
    );
  }

  Future<JarvisRepresentativeAssistResponse> representativeAssist({
    required String userId,
    String action = 'propose',
    String? permissionKey,
    String title = '',
    String description = '',
  }) {
    return _api.representativeAssist(
      userId: userId,
      action: action,
      permissionKey: permissionKey,
      title: title,
      description: description,
    );
  }

  Future<JarvisRepresentativeAssistResponse> representativeDelegate({
    required String userId,
    String permissionKey = 'schedule_reminder',
    String title = '',
    String description = '',
  }) {
    return _api.representativeDelegate(
      userId: userId,
      permissionKey: permissionKey,
      title: title,
      description: description,
    );
  }

  Future<JarvisRepresentativeAssistResponse> representativeExplain({
    required String userId,
    String permissionKey = 'draft_reply',
    String surface = 'me',
  }) {
    return _api.representativeExplain(
      userId: userId,
      permissionKey: permissionKey,
      surface: surface,
    );
  }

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

  Future<JarvisRepresentativeAssistResponse> representativeInterrupt({
    required String userId,
    String? taskId,
  }) {
    return _api.representativeInterrupt(userId: userId, taskId: taskId);
  }

  Future<JarvisRepresentativeAssistResponse> representativePermissions({
    required String userId,
  }) {
    return _api.representativePermissions(userId: userId);
  }

  Future<JarvisRepresentativeAssistResponse> representativePropose({
    required String userId,
    String permissionKey = 'draft_reply',
    String title = '',
    String description = '',
    String surface = 'me',
  }) {
    return _api.representativePropose(
      userId: userId,
      permissionKey: permissionKey,
      title: title,
      description: description,
      surface: surface,
    );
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

  Future<JarvisRepresentativeAssistResponse> representativeRun({
    required String userId,
    String permissionKey = 'open_home',
    String title = '',
    bool autoExecute = false,
    bool userConfirmed = false,
  }) {
    return _api.representativeRun(
      userId: userId,
      permissionKey: permissionKey,
      title: title,
      autoExecute: autoExecute,
      userConfirmed: userConfirmed,
    );
  }

  Future<JarvisResearchAssistResponse> researchAssist({
    required String userId,
    String text = '',
  }) {
    return _api.researchAssist(userId: userId, text: text);
  }

  Future<JarvisResearchAssistResponse> researchRun({
    required String userId,
    String text = '',
    bool offline = false,
    bool allowWeb = true,
  }) {
    return _api.researchRun(
      userId: userId,
      text: text,
      offline: offline,
      allowWeb: allowWeb,
    );
  }

  Future<JarvisResearchAssistResponse> researchStatus({
    required String userId,
  }) {
    return _api.researchStatus(userId: userId);
  }

  Future<JarvisResilienceAssistResponse> resilienceAssist({
    required String userId,
    String text = '',
  }) {
    return _api.resilienceAssist(userId: userId, text: text);
  }

  Future<JarvisResilienceAssistResponse> resilienceFailover({
    required String userId,
    required String component,
    bool allowExternal = false,
    bool consentExternal = false,
  }) {
    return _api.resilienceFailover(
      userId: userId,
      component: component,
      allowExternal: allowExternal,
      consentExternal: consentExternal,
    );
  }

  Future<JarvisResilienceAssistResponse> resilienceNetwork({
    required String userId,
    required String event,
    String? operationId,
  }) {
    return _api.resilienceNetwork(
      userId: userId,
      event: event,
      operationId: operationId,
    );
  }

  Future<JarvisResilienceAssistResponse> resilienceResync({
    required String userId,
    Map<String, dynamic> hostState = const {},
  }) {
    return _api.resilienceResync(userId: userId, hostState: hostState);
  }

  Future<JarvisResilienceAssistResponse> resilienceStatus({
    required String userId,
  }) {
    return _api.resilienceStatus(userId: userId);
  }

  Future<JarvisCommandResponse> resolveAction({
    required String userId,
    String text = '',
    String? actionId,
    Map<String, dynamic>? params,
    Map<String, dynamic>? context,
    String source = 'funet_voice',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
        'context': context ?? <String, dynamic>{},
        'params': params ?? <String, dynamic>{},
        if (actionId != null && actionId.isNotEmpty) 'actionId': actionId,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/actions/resolve'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Je rencontre un problème pour joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.scenarioSimulationAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationDryRun({
    required String userId,
    String text = '',
  }) {
    return _api.scenarioSimulationDryRun(userId: userId, text: text);
  }

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationStatus({
    required String userId,
  }) {
    return _api.scenarioSimulationStatus(userId: userId);
  }

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationWhatIf({
    required String userId,
    String text = '',
  }) {
    return _api.scenarioSimulationWhatIf(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingAssist({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingAssist(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingDetect({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingDetect(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingRun({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingRun(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingStatus({
    required String userId,
  }) {
    return _api.selfHealingStatus(userId: userId);
  }

  Future<JarvisSemanticAssistResponse> semanticAnalyze({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticAnalyze(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisSemanticAssistResponse> semanticAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticAssist(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisSemanticAssistResponse> semanticAwareness({
    required String userId,
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticAwareness(userId: userId, context: context);
  }

  Future<JarvisSemanticAssistResponse> semanticConcepts({
    required String userId,
  }) {
    return _api.semanticConcepts(userId: userId);
  }

  Future<JarvisSemanticAssistResponse> semanticResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticResolve(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisSemanticAssistResponse> semanticSearch({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticSearch(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisCommandResponse> sendAssistant({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    final response = await _postAssistant(
      path: '/jarvis/assistant',
      userId: userId,
      text: text,
      source: source,
      context: context,
    );
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisChatResponse> sendChat({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) {
    return _sendChatPath(
      path: '/chat/$userId',
      message: message,
      context: context,
    );
  }

  Future<JarvisChatResponse> sendChatV1({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final v1 = await _sendChatPath(
      path: '/v1/jarvis/chat/$userId',
      message: message,
      context: context,
    );
    if (!v1.isUnavailable) return v1;
    return sendChat(userId: userId, message: message, context: context);
  }

  Future<JarvisCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    final response = await _postAssistant(
      path: '/jarvis/command',
      userId: userId,
      text: text,
      source: source,
    );
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisCommandResponse> sendCore({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    var response = await _postAssistant(
      path: '/jarvis/core',
      userId: userId,
      text: text,
      source: source,
      context: context,
    );
    // Retrocompat if older jarvis_core builds lack /jarvis/core.
    if (!response.success && response.action == JarvisActions.unknown) {
      response = await _postAssistant(
        path: '/jarvis/assistant',
        userId: userId,
        text: text,
        source: source,
        context: context,
      );
    }
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisCommandResponse> sendTurn({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? sessionId,
    String? locale,
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    var response = await _api.sendTurnV1(
      userId: userId,
      text: text,
      context: context,
      source: source,
      sessionId: sessionId,
      locale: locale,
    );
    if (!response.success && response.action == JarvisActions.unknown) {
      response = await _api.sendCore(
        userId: userId,
        text: text,
        context: context,
        source: source,
      );
    }
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisCommandResponse> sendTurnV1({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? sessionId,
    String? locale,
  }) {
    return _postAssistant(
      path: '/v1/jarvis/turn',
      userId: userId,
      text: text,
      source: source,
      context: context,
      sessionId: sessionId,
      locale: locale,
    );
  }

  Future<JarvisCommandResponse> sendVoiceUtterance({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? locale,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const JarvisCommandResponse(
        success: true,
        action: JarvisActions.clarify,
        message:
            'Je n\'ai pas compris votre demande. Pouvez-vous reformuler ?',
        payload: {'voice': {'speak': true, 'neverSilent': true}},
      );
    }

    try {
      final body = <String, dynamic>{
        'text': trimmed,
        'context': context,
        'source': source,
        if (locale != null && locale.isNotEmpty) 'locale': locale,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session/$userId/utterance'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final payload =
            Map<String, dynamic>.from(json['payload'] as Map? ?? {});
        if (json['voice'] is Map) {
          payload.putIfAbsent(
            'voice',
            () => Map<String, dynamic>.from(json['voice'] as Map),
          );
        }
        if (json['sessionId'] != null) {
          payload.putIfAbsent('sessionId', () => json['sessionId']);
        }
        return JarvisCommandResponse(
          success: json['success'] == true,
          action: json['action'] as String? ?? JarvisActions.unknown,
          message: json['message'] as String? ?? '',
          payload: payload,
          requiresConfirmation: json['requiresConfirmation'] == true ||
              json['requires_confirmation'] == true,
        );
      }

      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: response.statusCode >= 500
            ? 'Je rencontre un problème pour exécuter cette action.'
            : 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Je rencontre un problème pour joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisSimulationAssistResponse> simulationAssist({
    required String userId,
    String text = '',
  }) {
    return _api.simulationAssist(userId: userId, text: text);
  }

  Future<JarvisSimulationAssistResponse> simulationCompare({
    required String userId,
    String text = '',
  }) {
    return _api.simulationCompare(userId: userId, text: text);
  }

  Future<JarvisSimulationAssistResponse> simulationRun({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.simulationRun(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisSimulationAssistResponse> simulationStatus({
    required String userId,
  }) {
    return _api.simulationStatus(userId: userId);
  }

  Future<JarvisSituationalAssistResponse> situationalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.situationalAssist(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningAssist({
    required String userId,
    String text = '',
  }) {
    return _api.situationalReasoningAssist(userId: userId, text: text);
  }

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningResolve({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.situationalReasoningResolve(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningStatus({
    required String userId,
  }) {
    return _api.situationalReasoningStatus(userId: userId);
  }

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningSynthesize({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) {
    return _api.situationalReasoningSynthesize(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisSituationalAssistResponse> situationalResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) {
    return _api.situationalResolve(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisSituationalAssistResponse> situationalSnapshot({
    required String userId,
    String scope = 'private',
    String window = 'immediate',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.situationalSnapshot(
      userId: userId,
      scope: scope,
      window: window,
      funetState: funetState,
    );
  }

  Future<JarvisSituationalAssistResponse> situationalStatus({
    required String userId,
  }) {
    return _api.situationalStatus(userId: userId);
  }

  Future<JarvisSocialAssistResponse> socialAssist({
    required String userId,
    required String question,
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) {
    return _api.socialAssist(
      userId: userId,
      question: question,
      surface: surface,
      interests: interests,
      recentTopics: recentTopics,
      publicSignals: publicSignals,
    );
  }

  Future<JarvisSocialAssistResponse> socialDiscover({
    required String userId,
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) {
    return _api.socialDiscover(
      userId: userId,
      interests: interests,
      recentTopics: recentTopics,
      publicSignals: publicSignals,
    );
  }

  Future<bool> socialFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? topic,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/social/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (topic != null) 'topic': topic,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisSocialAssistResponse> socialNotificationsAssist({
    required String userId,
    List<Map<String, dynamic>> notificationHints = const [],
  }) {
    return _api.socialNotificationsAssist(
      userId: userId,
      notificationHints: notificationHints,
    );
  }

  Future<JarvisSocialAssistResponse> socialRecommend({
    required String userId,
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) {
    return _api.socialRecommend(
      userId: userId,
      surface: surface,
      interests: interests,
      recentTopics: recentTopics,
      publicSignals: publicSignals,
    );
  }

  Future<JarvisSocialAssistResponse> socialTrends({
    required String userId,
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) {
    return _api.socialTrends(
      userId: userId,
      recentTopics: recentTopics,
      publicSignals: publicSignals,
    );
  }

  Future<bool> stopVoiceSession({required String userId}) async {
    try {
      final response = await http
          .post(_uri('/v1/jarvis/voice/session/$userId/stop'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
    bool force = false,
  }) {
    return _api.strategicPlanningAssist(
      userId: userId,
      text: text,
      options: options,
      force: force,
    );
  }

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningPlan({
    required String userId,
    String text = '',
    bool force = false,
    Map<String, dynamic>? funetState,
  }) {
    return _api.strategicPlanningPlan(
      userId: userId,
      text: text,
      force: force,
      funetState: funetState,
    );
  }

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningStatus({
    required String userId,
  }) {
    return _api.strategicPlanningStatus(userId: userId);
  }

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningUnderstand({
    required String userId,
    String text = '',
  }) {
    return _api.strategicPlanningUnderstand(userId: userId, text: text);
  }

  Future<JarvisTrustSafetyAssistResponse> trustAccount({
    required String userId,
    List<Map<String, dynamic>> signals = const [],
  }) {
    return _api.trustAccount(userId: userId, signals: signals);
  }

  Future<JarvisTrustSafetyAssistResponse> trustAnalyze({
    required String userId,
    String text = '',
    String eventType = 'content',
    String surface = 'post',
    String mediaType = 'text',
    List<String> mediaHints = const [],
    List<Map<String, dynamic>> signals = const [],
    bool consentAnalyze = true,
  }) {
    return _api.trustAnalyze(
      userId: userId,
      text: text,
      eventType: eventType,
      surface: surface,
      mediaType: mediaType,
      mediaHints: mediaHints,
      signals: signals,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<JarvisTrustSafetyAssistResponse> trustAssist({
    required String userId,
    String text = '',
    String eventType = 'content',
    String mediaType = 'text',
  }) {
    return _api.trustAssist(
      userId: userId,
      text: text,
      eventType: eventType,
      mediaType: mediaType,
    );
  }

  Future<JarvisTrustSafetyAssistResponse> trustContent({
    required String userId,
    String text = '',
    String mediaType = 'text',
    List<String> mediaHints = const [],
  }) {
    return _api.trustContent(
      userId: userId,
      text: text,
      mediaType: mediaType,
      mediaHints: mediaHints,
    );
  }

  Future<JarvisUnderstandingAssistResponse> understandingAnalyze({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String source = 'funet_voice',
  }) {
    return _api.understandingAnalyze(
      userId: userId,
      text: text,
      context: context,
      source: source,
    );
  }

  Future<JarvisUnderstandingAssistResponse> understandingAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) {
    return _api.understandingAssist(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisUnderstandingFusionResponse> understandingFusionAssist({
    required String userId,
    String text = '',
  }) {
    return _api.understandingFusionAssist(userId: userId, text: text);
  }

  Future<JarvisUnderstandingFusionResponse> understandingFusionExplain({
    required String userId,
    String text = '',
  }) {
    return _api.understandingFusionExplain(userId: userId, text: text);
  }

  Future<JarvisUnderstandingFusionResponse> understandingFusionStatus({
    required String userId,
  }) {
    return _api.understandingFusionStatus(userId: userId);
  }

  Future<JarvisUnderstandingFusionResponse> understandingFusionUnderstand({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.understandingFusionUnderstand(
      userId: userId,
      text: text,
      context: context,
      funetState: funetState,
    );
  }

  Future<JarvisUnderstandingAssistResponse> understandingLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'alias': alias,
        'target': target,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/understanding/learn'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUnderstandingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingAssistResponse(
        success: false,
        message: 'Learn alias failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingAssistResponse(
        success: false,
        message: 'Impossible de joindre Understanding.',
      );
    }
  }

  Future<JarvisUnderstandingAssistResponse> understandingResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String source = 'funet_voice',
  }) {
    return _api.understandingResolve(
      userId: userId,
      text: text,
      context: context,
      source: source,
    );
  }

  Future<JarvisUniversalResearchAssistResponse> universalResearch({
    required String userId,
    String text = '',
    bool offline = false,
    List<Map<String, dynamic>>? sources,
  }) {
    return _api.universalResearch(
      userId: userId,
      text: text,
      offline: offline,
      sources: sources,
    );
  }

  Future<JarvisUniversalResearchAssistResponse> universalResearchAssist({
    required String userId,
    String text = '',
    bool offline = false,
  }) {
    return _api.universalResearchAssist(
      userId: userId,
      text: text,
      offline: offline,
    );
  }

  Future<JarvisUniversalResearchAssistResponse> universalResearchCompare({
    required String userId,
    String text = '',
  }) {
    return _api.universalResearchCompare(userId: userId, text: text);
  }

  Future<JarvisUniversalResearchAssistResponse> universalResearchStatus({
    required String userId,
  }) {
    return _api.universalResearchStatus(userId: userId);
  }

  Future<JarvisUserModelAssistResponse> userModelAdapt({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.userModelAdapt(
      userId: userId,
      text: text,
      funetState: funetState,
    );
  }

  Future<JarvisUserModelAssistResponse> userModelAssist({
    required String userId,
    String text = '',
  }) {
    return _api.userModelAssist(userId: userId, text: text);
  }

  Future<JarvisUserModelAssistResponse> userModelSnapshot({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.userModelSnapshot(userId: userId, funetState: funetState);
  }

  Future<JarvisUserModelAssistResponse> userModelStatus({
    required String userId,
  }) {
    return _api.userModelStatus(userId: userId);
  }

  Future<JarvisVisionAssistResponse> visionAccessibility({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    String question = '',
    bool consentAnalyze = true,
  }) {
    return _api.visionAccessibility(
      userId: userId,
      mediaType: mediaType,
      mediaHints: mediaHints,
      question: question,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<JarvisVisionAssistResponse> visionAltText({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) {
    return _api.visionAltText(
      userId: userId,
      mediaType: mediaType,
      mediaHints: mediaHints,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<JarvisVisionAssistResponse> visionAnalyze({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    String question = '',
    bool consentAnalyze = true,
  }) {
    return _api.visionAnalyze(
      userId: userId,
      mediaType: mediaType,
      mediaHints: mediaHints,
      question: question,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<JarvisVisionAssistResponse> visionAssist({
    required String userId,
    required String question,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) {
    return _api.visionAssist(
      userId: userId,
      question: question,
      mediaType: mediaType,
      mediaHints: mediaHints,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<bool> visionFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/vision/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisVisionAssistResponse> visionOcr({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) {
    return _api.visionOcr(
      userId: userId,
      mediaType: mediaType,
      mediaHints: mediaHints,
      consentAnalyze: consentAnalyze,
    );
  }

  Future<bool> wipeMemory({required String userId}) {
    return _api.deleteMemory(userId: userId);
  }

  Future<JarvisWorldModelAssistResponse> worldModelAssist({
    required String userId,
    String text = '',
  }) {
    return _api.worldModelAssist(userId: userId, text: text);
  }

  Future<JarvisWorldModelAssistResponse> worldModelResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) {
    return _api.worldModelResolve(
      userId: userId,
      text: text,
      context: context,
    );
  }

  Future<JarvisWorldModelAssistResponse> worldModelSnapshot({
    required String userId,
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.worldModelSnapshot(
      userId: userId,
      scope: scope,
      funetState: funetState,
    );
  }

  Future<JarvisWorldModelAssistResponse> worldModelStatus({
    required String userId,
  }) {
    return _api.worldModelStatus(userId: userId);
  }