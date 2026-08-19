/// Official FUNET → JARVIS Core public client.
///
/// FUNET UI / voice talk only through this façade. Internal engines stay on
/// the server. Local offline helpers (awareness, jarvis_sdk fallback) are
/// adapters — not a second public API.
library;

import 'package:funet/core/jarvis/jarvis_api_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Public Integration Client — single entry for host ↔ JARVIS Core HTTP.
class JarvisClient {
  JarvisClient({JarvisApiClient? api, String? baseUrl})
      : _api = api ?? JarvisApiClient(baseUrl: baseUrl);

  final JarvisApiClient _api;

  /// Base URL used for this client (Web / Android / dart-define).
  String get baseUrl => _api.baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  /// Liveness — prefers `/v1/jarvis/status`, falls back to `/health`.
  Future<bool> ping() async {
    final v1 = await _api.pingPath('/v1/jarvis/status');
    if (v1) return true;
    return _api.pingHealth();
  }

  /// Fast command path (compat) — navigation / publish / search heuristics.
  Future<JarvisCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) {
    return _api.sendCommand(userId: userId, text: text, source: source);
  }

  /// Canonical intelligence turn — `POST /v1/jarvis/turn`.
  ///
  /// Falls back to `/jarvis/core` then `/jarvis/assistant` for older servers.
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

  /// Chat UI — text reply only (`POST /v1/jarvis/chat/{id}` → `/chat/{id}`).
  Future<JarvisChatResponse> sendChat({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) {
    return _api.sendChatV1(
      userId: userId,
      message: message,
      context: context,
    );
  }

  /// Report a usage event to Core Memory (no local intelligence).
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

  /// Fetch sanitized memory context for UI display only.
  Future<Map<String, dynamic>?> fetchMemoryContext({required String userId}) {
    return _api.getMemoryContext(userId: userId);
  }

  /// Right to be forgotten — wipe Core memory for this user.
  Future<bool> wipeMemory({required String userId}) {
    return _api.deleteMemory(userId: userId);
  }

  Future<Map<String, dynamic>?> searchMemory({
    required String userId,
    required String query,
  }) {
    return _api.searchMemory(userId: userId, query: query);
  }

  Future<Map<String, dynamic>?> listMemoryItems({required String userId}) {
    return _api.listMemoryItems(userId: userId);
  }

  Future<bool> forgetMemoryItem({
    required String userId,
    required String itemId,
  }) {
    return _api.forgetMemoryItem(userId: userId, itemId: itemId);
  }

  Future<Map<String, dynamic>?> memoryAssist({
    required String userId,
    String text = '',
  }) {
    return _api.memoryAssist(userId: userId, text: text);
  }

  /// Start Voice First session on JARVIS Core (policy only — mic stays on device).
  Future<Map<String, dynamic>?> startVoiceSession({
    required String userId,
    String locale = 'fr_FR',
    bool alwaysOnPrepared = false,
  }) {
    return _api.startVoiceSession(
      userId: userId,
      locale: locale,
      alwaysOnPrepared: alwaysOnPrepared,
    );
  }

  /// Stop Core voice session.
  Future<bool> stopVoiceSession({required String userId}) {
    return _api.stopVoiceSession(userId: userId);
  }

  /// Current Core voice phase / session id.
  Future<Map<String, dynamic>?> fetchVoiceSession({required String userId}) {
    return _api.getVoiceSession(userId: userId);
  }

  /// Ask Core if transcript contains a wake phrase.
  Future<Map<String, dynamic>?> checkWakeWord({required String text}) {
    return _api.checkWakeWord(text: text);
  }

  /// Voice First utterance — `POST /v1/jarvis/voice/session/{id}/utterance`.
  ///
  /// Prefer this for continuous voice; falls back to [sendTurn] if unavailable.
  Future<JarvisCommandResponse> sendVoiceUtterance({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? locale,
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    var response = await _api.sendVoiceUtterance(
      userId: userId,
      text: text,
      context: context,
      source: source,
      locale: locale,
    );
    if (!response.success && response.action == JarvisActions.unknown) {
      response = await sendTurn(
        userId: userId,
        text: text,
        context: context,
        source: source,
        locale: locale,
      );
    }
    // Never leave the host without something to speak.
    if (response.message.trim().isEmpty) {
      response = JarvisCommandResponse(
        success: response.success,
        action: response.action,
        message:
            'Je n\'ai pas compris votre demande. Pouvez-vous reformuler ?',
        payload: response.payload,
        requiresConfirmation: response.requiresConfirmation,
      );
    }
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  /// Advanced Action Engine — list Core action catalogue (no local decisions).
  Future<List<Map<String, dynamic>>> fetchActionCatalog({String? category}) {
    return _api.fetchActionCatalog(category: category);
  }

  /// Resolve NL or direct actionId via Core Action Engine.
  Future<JarvisCommandResponse> resolveAction({
    required String userId,
    String text = '',
    String? actionId,
    Map<String, dynamic>? params,
    Map<String, dynamic>? context,
    String source = 'funet_voice',
  }) {
    return _api.resolveAction(
      userId: userId,
      text: text,
      actionId: actionId,
      params: params,
      context: context,
      source: source,
    );
  }

  /// Report host execution outcome to Core (errors never silent).
  Future<JarvisCommandResponse> reportActionResult({
    required String userId,
    required String actionId,
    required bool success,
    String? errorCode,
    String? detail,
    Map<String, dynamic>? payload,
  }) {
    return _api.reportActionResult(
      userId: userId,
      actionId: actionId,
      success: success,
      errorCode: errorCode,
      detail: detail,
      payload: payload,
    );
  }

  /// Creator Intelligence — full pre-publish recommendations (Core only).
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

  Future<JarvisCreatorAssistResponse> creatorCaption({
    required String userId,
    required String text,
    String? style,
  }) {
    return _api.creatorCaption(userId: userId, text: text, style: style);
  }

  Future<JarvisCreatorAssistResponse> creatorHashtags({
    required String userId,
    required String text,
  }) {
    return _api.creatorHashtags(userId: userId, text: text);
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

  /// Fusion Intelligence — session analyze (ephemeral).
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

  /// Social Intelligence — recommendations (Core only, public signals).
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

  Future<JarvisSocialAssistResponse> socialNotificationsAssist({
    required String userId,
    List<Map<String, dynamic>> notificationHints = const [],
  }) {
    return _api.socialNotificationsAssist(
      userId: userId,
      notificationHints: notificationHints,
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

  /// Vision & Accessibility — consent-gated Core analysis (no local vision AI).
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

  /// Goal & Collaboration — Core planning (never auto-applied).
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

  Future<JarvisGoalsAssistResponse> goalsSuggest({required String userId}) {
    return _api.goalsSuggest(userId: userId);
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

  Future<JarvisGoalsAssistResponse> goalsProgress({
    required String userId,
    String? goalId,
  }) {
    return _api.goalsProgress(userId: userId, goalId: goalId);
  }

  Future<JarvisGoalsAssistResponse> goalsDelete({
    required String userId,
    required String goalId,
  }) {
    return _api.goalsDelete(userId: userId, goalId: goalId);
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

  Future<JarvisGoalsAssistResponse> goalsRunPause({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunPause(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunResume({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunResume(userId: userId, runId: runId);
  }

  Future<JarvisGoalsAssistResponse> goalsRunInterrupt({
    required String userId,
    String? runId,
  }) {
    return _api.goalsRunInterrupt(userId: userId, runId: runId);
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

  Future<JarvisGoalsAssistResponse> goalsConflicts({required String userId}) {
    return _api.goalsConflicts(userId: userId);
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

  /// Live Multilingual — Core translation (display under user control).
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

  /// Trust & Safety — advisory Core protection (never auto-irreversible).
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

  Future<JarvisTrustSafetyAssistResponse> trustAccount({
    required String userId,
    List<Map<String, dynamic>> signals = const [],
  }) {
    return _api.trustAccount(userId: userId, signals: signals);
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

  /// AI Representative Mode — Core decides; host displays / applies.
  Future<JarvisRepresentativeAssistResponse> representativePermissions({
    required String userId,
  }) {
    return _api.representativePermissions(userId: userId);
  }

  Future<JarvisRepresentativeAssistResponse> representativeGrant({
    required String userId,
    required String permissionKey,
    String level = 'propose',
    bool granted = true,
    bool consentStore = false,
  }) {
    return _api.representativeGrant(
      userId: userId,
      permissionKey: permissionKey,
      level: level,
      granted: granted,
      consentStore: consentStore,
    );
  }

  Future<JarvisRepresentativeAssistResponse> representativeRevoke({
    required String userId,
    required String permissionKey,
  }) {
    return _api.representativeRevoke(
      userId: userId,
      permissionKey: permissionKey,
    );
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

  Future<JarvisRepresentativeAssistResponse> representativeInterrupt({
    required String userId,
    String? taskId,
  }) {
    return _api.representativeInterrupt(userId: userId, taskId: taskId);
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

  /// Advanced Understanding — Core NLU assist (no local understanding engine).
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

  Future<JarvisUnderstandingAssistResponse> understandingLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) {
    return _api.understandingLearn(
      userId: userId,
      alias: alias,
      target: target,
      consentStore: consentStore,
    );
  }

  /// Intent Understanding — Core classifies goals; host executes actions.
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

  Future<JarvisIntentAssistResponse> intentLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) {
    return _api.intentLearn(
      userId: userId,
      alias: alias,
      target: target,
      consentStore: consentStore,
    );
  }

  // ----- Étape 16 — Self Correction (display only, no local brain) -----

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

  Future<JarvisCorrectionAssistResponse> correctionDiagnose({
    required String userId,
  }) {
    return _api.correctionDiagnose(userId: userId);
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

  // ----- Étape 17 — Decision Assistant (display only) -----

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

  // ----- Étape 18 — Command Prediction (display only) -----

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

  Future<JarvisPredictionAssistResponse> predictionHabits({
    required String userId,
  }) {
    return _api.predictionHabits(userId: userId);
  }

  // ----- Étape 19 — Unified Orchestrator (observe / display only) -----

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

  Future<JarvisLearningAssistResponse> learningList({
    required String userId,
  }) {
    return _api.learningList(userId: userId);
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

  Future<JarvisLearningAssistResponse> learningExplain({
    required String userId,
    String? entryId,
  }) {
    return _api.learningExplain(userId: userId, entryId: entryId);
  }

  Future<JarvisLearningAssistResponse> learningConflicts({
    required String userId,
  }) {
    return _api.learningConflicts(userId: userId);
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

  Future<JarvisSemanticAssistResponse> semanticConcepts({
    required String userId,
  }) {
    return _api.semanticConcepts(userId: userId);
  }

  Future<JarvisSemanticAssistResponse> semanticAwareness({
    required String userId,
    Map<String, dynamic> context = const {},
  }) {
    return _api.semanticAwareness(userId: userId, context: context);
  }

  Future<JarvisHealthAssistResponse> healthStatus({
    required String userId,
  }) {
    return _api.healthStatus(userId: userId);
  }

  Future<JarvisHealthAssistResponse> healthHeartbeat({
    required String userId,
  }) {
    return _api.healthHeartbeat(userId: userId);
  }

  Future<JarvisHealthAssistResponse> healthExplain({
    required String userId,
    bool developer = false,
  }) {
    return _api.healthExplain(userId: userId, developer: developer);
  }

  Future<JarvisHealthAssistResponse> healthAssist({
    required String userId,
    String text = '',
  }) {
    return _api.healthAssist(userId: userId, text: text);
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

  Future<JarvisResilienceAssistResponse> resilienceStatus({
    required String userId,
  }) {
    return _api.resilienceStatus(userId: userId);
  }

  Future<JarvisResilienceAssistResponse> resilienceAssist({
    required String userId,
    String text = '',
  }) {
    return _api.resilienceAssist(userId: userId, text: text);
  }

  Future<JarvisResilienceAssistResponse> resilienceResync({
    required String userId,
    Map<String, dynamic> hostState = const {},
  }) {
    return _api.resilienceResync(userId: userId, hostState: hostState);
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

  Future<JarvisOptimizeAssistResponse> optimizeStatus({
    required String userId,
  }) {
    return _api.optimizeStatus(userId: userId);
  }

  Future<JarvisOptimizeAssistResponse> optimizeAssist({
    required String userId,
    String text = '',
  }) {
    return _api.optimizeAssist(userId: userId, text: text);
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

  Future<JarvisOptimizeAssistResponse> optimizeReport({
    required String userId,
  }) {
    return _api.optimizeReport(userId: userId);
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

  Future<JarvisPredictiveAssistResponse> predictiveStatus({
    required String userId,
  }) {
    return _api.predictiveStatus(userId: userId);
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
  }) {
    return _api.predictiveFeedback(
      userId: userId,
      suggestionId: suggestionId,
      accepted: accepted,
      ignored: ignored,
    );
  }

  Future<JarvisWorldModelAssistResponse> worldModelStatus({
    required String userId,
  }) {
    return _api.worldModelStatus(userId: userId);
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

  Future<JarvisWorldModelAssistResponse> worldModelAssist({
    required String userId,
    String text = '',
  }) {
    return _api.worldModelAssist(userId: userId, text: text);
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningStatus({
    required String userId,
  }) {
    return _api.deepReasoningStatus(userId: userId);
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

  Future<JarvisDeepReasoningAssistResponse> deepReasoningWhatIf({
    required String userId,
    String text = '',
  }) {
    return _api.deepReasoningWhatIf(userId: userId, text: text);
  }

  Future<JarvisDeepReasoningAssistResponse> deepReasoningAssist({
    required String userId,
    String text = '',
  }) {
    return _api.deepReasoningAssist(userId: userId, text: text);
  }

  Future<JarvisMissionAssistResponse> missionStatus({
    required String userId,
  }) {
    return _api.missionStatus(userId: userId);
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

  Future<JarvisMissionAssistResponse> missionProgress({
    required String userId,
    required String missionId,
  }) {
    return _api.missionProgress(userId: userId, missionId: missionId);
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

  Future<JarvisSituationalAssistResponse> situationalStatus({
    required String userId,
  }) {
    return _api.situationalStatus(userId: userId);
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

  Future<JarvisProactiveAssistResponse> proactiveStatus({
    required String userId,
  }) {
    return _api.proactiveStatus(userId: userId);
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

  Future<JarvisProactiveAssistResponse> proactiveDigest({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.proactiveDigest(userId: userId, funetState: funetState);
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

  Future<JarvisMultimodalAssistResponse> multimodalStatus({
    required String userId,
  }) {
    return _api.multimodalStatus(userId: userId);
  }

  Future<JarvisMultimodalAssistResponse> multimodalResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> image = const {},
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> audio = const {},
  }) {
    return _api.multimodalResolve(
      userId: userId,
      text: text,
      image: image,
      funetState: funetState,
      audio: audio,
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

  Future<JarvisUserModelAssistResponse> userModelStatus({
    required String userId,
  }) {
    return _api.userModelStatus(userId: userId);
  }

  Future<JarvisUserModelAssistResponse> userModelSnapshot({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) {
    return _api.userModelSnapshot(userId: userId, funetState: funetState);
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

  Future<JarvisResearchAssistResponse> researchStatus({
    required String userId,
  }) {
    return _api.researchStatus(userId: userId);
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

  Future<JarvisResearchAssistResponse> researchAssist({
    required String userId,
    String text = '',
  }) {
    return _api.researchAssist(userId: userId, text: text);
  }

  Future<JarvisCreativeAssistResponse> creativeStatus({
    required String userId,
  }) {
    return _api.creativeStatus(userId: userId);
  }

  Future<JarvisCreativeAssistResponse> creativeGenerate({
    required String userId,
    String text = '',
  }) {
    return _api.creativeGenerate(userId: userId, text: text);
  }

  Future<JarvisCreativeAssistResponse> creativeVariants({
    required String userId,
    String text = '',
    int count = 3,
  }) {
    return _api.creativeVariants(userId: userId, text: text, count: count);
  }

  Future<JarvisCreativeAssistResponse> creativeAssist({
    required String userId,
    String text = '',
  }) {
    return _api.creativeAssist(userId: userId, text: text);
  }

  Future<JarvisSimulationAssistResponse> simulationStatus({
    required String userId,
  }) {
    return _api.simulationStatus(userId: userId);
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

  Future<JarvisSimulationAssistResponse> simulationCompare({
    required String userId,
    String text = '',
  }) {
    return _api.simulationCompare(userId: userId, text: text);
  }

  Future<JarvisSimulationAssistResponse> simulationAssist({
    required String userId,
    String text = '',
  }) {
    return _api.simulationAssist(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingStatus({
    required String userId,
  }) {
    return _api.selfHealingStatus(userId: userId);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingRun({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingRun(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingDetect({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingDetect(userId: userId, text: text);
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingAssist({
    required String userId,
    String text = '',
  }) {
    return _api.selfHealingAssist(userId: userId, text: text);
  }

  Future<JarvisDistributedAssistResponse> distributedStatus({
    required String userId,
  }) {
    return _api.distributedStatus(userId: userId);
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

  Future<JarvisDistributedAssistResponse> distributedAssist({
    required String userId,
    String text = '',
  }) {
    return _api.distributedAssist(userId: userId, text: text);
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

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningAssist({
    required String userId,
    String text = '',
  }) {
    return _api.situationalReasoningAssist(userId: userId, text: text);
  }

  Future<JarvisCausalReasoningAssistResponse> causalReasoningStatus({
    required String userId,
  }) {
    return _api.causalReasoningStatus(userId: userId);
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

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisRecommend({
    required String userId,
    String text = '',
  }) {
    return _api.knowledgeSynthesisRecommend(userId: userId, text: text);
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

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphStatus({
    required String userId,
  }) {
    return _api.knowledgeGraphStatus(userId: userId);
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

  Future<JarvisAnticipationAssistResponse> anticipationStatus({
    required String userId,
  }) {
    return _api.anticipationStatus(userId: userId);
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

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationStatus({
    required String userId,
  }) {
    return _api.missionOrchestrationStatus(userId: userId);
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

  Future<JarvisEvolutionAssistResponse> evolutionStatus({
    required String userId,
  }) {
    return _api.evolutionStatus(userId: userId);
  }

  Future<JarvisEvolutionAssistResponse> evolutionReport({
    required String userId,
  }) {
    return _api.evolutionReport(userId: userId);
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

  Future<JarvisUniversalResearchAssistResponse> universalResearchStatus({
    required String userId,
  }) {
    return _api.universalResearchStatus(userId: userId);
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

  Future<JarvisUniversalResearchAssistResponse> universalResearchCompare({
    required String userId,
    String text = '',
  }) {
    return _api.universalResearchCompare(userId: userId, text: text);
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

  Future<JarvisRelationalAssistResponse> relationalQuery({
    required String userId,
    String text = '',
  }) {
    return _api.relationalQuery(userId: userId, text: text);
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

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationDryRun({
    required String userId,
    String text = '',
  }) {
    return _api.scenarioSimulationDryRun(userId: userId, text: text);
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
}
