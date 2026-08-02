import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/creator/creator_engine.dart';
import 'package:funet/jarvis/agents/vision/image_analyzer.dart';
import 'package:funet/jarvis/agents/vision/vision_connector.dart';
import 'package:funet/jarvis/agents/vision/visual_context.dart';

/// Vision-specific intent.
enum VisionIntent {
  analyzeImage,
  publishAssist,
  cameraAccess,
  genericVision,
}

/// Optional FUNET media UI hooks — no-op by default.
abstract class VisionFunetBridge {
  void openImagePicker();
  void requestCameraPermission();
}

class NoopVisionFunetBridge implements VisionFunetBridge {
  @override
  void openImagePicker() {}

  @override
  void requestCameraPermission() {}
}

/// Vision Engine — authorized visual understanding for FUNET.
///
/// Extends the previous stub; Azure live calls remain prepared via [VisionConnector].
class VisionEngine extends JarvisSpecializedAgent {
  VisionEngine({
    VisualContext? visualContext,
    ImageAnalyzer? imageAnalyzer,
    VisionConnector? connector,
    CreatorEngine? creatorEngine,
    VisionFunetBridge? funetBridge,
    bool cameraPermissionGranted = false,
  })  : _visualContext = visualContext ?? VisualContext(),
        _analyzer = imageAnalyzer ?? ImageAnalyzer(),
        _connector = connector ?? VisionConnector(),
        _creator = creatorEngine ?? CreatorEngine(),
        _bridge = funetBridge ?? NoopVisionFunetBridge(),
        _cameraPermissionGranted = cameraPermissionGranted;

  final VisualContext _visualContext;
  final ImageAnalyzer _analyzer;
  final VisionConnector _connector;
  final CreatorEngine _creator;
  final VisionFunetBridge _bridge;
  final bool _cameraPermissionGranted;

  VisualContext get visualContext => _visualContext;
  ImageAnalyzer get imageAnalyzer => _analyzer;
  VisionConnector get connector => _connector;
  CreatorEngine get creatorEngine => _creator;

  static const String handlerEngine = 'vision_engine';
  static const String handlerAnalyzer = 'image_analyzer';
  static const String handlerCreator = 'vision_creator';
  static const String handlerConnector = 'vision_connector';

  @override
  JarvisAgentId get id => JarvisAgentId.vision;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    final intent = resolveIntent(request.text);

    if (intent == VisionIntent.cameraAccess) {
      return _handleCamera(request);
    }

    request.contextManager?.observe(request.text);

    final hasPayload =
        request.contextManager?.conversation.extras['has_image'] == 'true';

    String? preferredLanguage;
    if (request.allowUserMemory) {
      preferredLanguage =
          readAuthorizedPreference(request, 'preferred_language');
    }

    final situation = _visualContext.build(
      utterance: request.text,
      screenId: request.contextManager?.conversation.screenId ??
          request.contextManager?.current.screenId,
      locale: request.contextManager?.conversation.locale,
      allowUserMemory: request.allowUserMemory,
      preferredLanguage: preferredLanguage,
      hasImagePayload: hasPayload,
    );

    final azure = await _connector.analyzeImage(
      hint: situation.forPublication
          ? 'visuel pour publication FUNET'
          : 'analyse d\'image autorisée',
    );

    final analysis = _analyzer.analyze(
      situation: situation,
      localDescription: azure.description,
    );

    if (intent == VisionIntent.publishAssist) {
      return _withCreator(request, analysis);
    }

    return AgentResult.selected(
      agentId: id,
      message:
          'Vision Engine — Image Analyzer : ${analysis.summary}',
      handler: handlerAnalyzer,
    );
  }

  Future<AgentResult> _withCreator(
    AgentRequest request,
    ImageAnalysisResult analysis,
  ) async {
    final creatorResult = await _creator.handle(
      AgentRequest(
        text:
            'Jarvis donne-moi une idée de publication basée sur : '
            '${analysis.caption}',
        contextManager: request.contextManager,
        memoryManager: request.memoryManager,
        allowUserMemory: request.allowUserMemory,
      ),
    );

    return AgentResult.selected(
      agentId: id,
      message:
          'Vision Engine → Creator Engine : ${analysis.caption} '
          '${creatorResult.message}',
      handler: handlerCreator,
    );
  }

  AgentResult _handleCamera(AgentRequest request) {
    if (_cameraPermissionGranted) {
      _bridge.requestCameraPermission();
      return AgentResult.selected(
        agentId: id,
        message: 'Accès caméra autorisé — prêt pour une capture FUNET.',
        handler: handlerEngine,
      );
    }
    return AgentResult.denied(
      'Accès caméra refusé : permission manquante. '
      'Autorisez la caméra dans les réglages FUNET (Web / Android) '
      'avant toute capture.',
    );
  }

  VisionIntent resolveIntent(String utterance) {
    final n = _normalize(utterance);
    if (_isCamera(n)) return VisionIntent.cameraAccess;
    if (_isPublishAssist(n)) return VisionIntent.publishAssist;
    if (_isAnalyze(n)) return VisionIntent.analyzeImage;
    return VisionIntent.genericVision;
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isCamera(String n) {
    return n.contains('accès caméra') ||
        n.contains('acces camera') ||
        n.contains('accès camera') ||
        n.contains('ouvre la caméra') ||
        n.contains('ouvre la camera') ||
        n.contains('utilise la caméra') ||
        n.contains('utilise la camera') ||
        n.contains('active la caméra') ||
        n.contains('active la camera') ||
        ((n.contains('caméra') || n.contains('camera')) &&
            (n.contains('accès') ||
                n.contains('acces') ||
                n.contains('permission') ||
                n.contains('autorise')));
  }

  bool _isPublishAssist(String n) {
    return (n.contains('image') || n.contains('photo') || n.contains('visuel')) &&
        (n.contains('publication') || n.contains('publier') || n.contains('post')) &&
        (n.contains('aide') ||
            n.contains('aider') ||
            n.contains('améliore') ||
            n.contains('idée') ||
            n.contains('idee'));
  }

  bool _isAnalyze(String n) {
    return n.contains('analyse cette image') ||
        n.contains('analyser cette image') ||
        n.contains('analyse une image') ||
        n.contains('analyser une image') ||
        n.contains('analyse cette photo') ||
        (n.contains('image') &&
            (n.contains('analyse') || n.contains('analyser')));
  }
}
