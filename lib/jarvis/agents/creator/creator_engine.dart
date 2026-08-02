import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/creator/content_analyzer.dart';
import 'package:funet/jarvis/agents/creator/content_assistant.dart';
import 'package:funet/jarvis/agents/creator/creator_context.dart';

/// Optional FUNET UI hooks (Publish / Flow / Fusion) — no-op by default.
abstract class CreatorFunetBridge {
  void openPublishComposer({String? hint});
  void openFlowCreate({String? hint});
  void openFusionAssist({String? hint});
}

class NoopCreatorFunetBridge implements CreatorFunetBridge {
  @override
  void openPublishComposer({String? hint}) {}

  @override
  void openFlowCreate({String? hint}) {}

  @override
  void openFusionAssist({String? hint}) {}
}

/// Creator Engine — coordinates creative tools for FUNET content.
///
/// Extends the previous stub; registry keeps the same [CreatorEngine] type.
class CreatorEngine extends JarvisSpecializedAgent {
  CreatorEngine({
    CreatorContext? creatorContext,
    ContentAnalyzer? analyzer,
    ContentAssistant? assistant,
    CreatorFunetBridge? funetBridge,
  })  : _creatorContext = creatorContext ?? CreatorContext(),
        _analyzer = analyzer ?? ContentAnalyzer(),
        _assistant = assistant ?? ContentAssistant(),
        _bridge = funetBridge ?? NoopCreatorFunetBridge();

  final CreatorContext _creatorContext;
  final ContentAnalyzer _analyzer;
  final ContentAssistant _assistant;
  final CreatorFunetBridge _bridge;

  ContentAnalyzer get analyzer => _analyzer;
  ContentAssistant get assistant => _assistant;
  CreatorContext get creatorContext => _creatorContext;

  static const String handlerEngine = 'creator_engine';
  static const String handlerAnalyzer = 'content_analyzer';
  static const String handlerAssistant = 'content_assistant';

  @override
  JarvisAgentId get id => JarvisAgentId.creator;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    final intent = resolveIntent(request.text);
    final situation = _creatorContext.build(request, intent: intent);

    switch (intent) {
      case CreatorIntent.suggestIdea:
        _bridge.openPublishComposer(hint: 'idea');
        final assist = _assistant.suggestIdea(situation);
        return AgentResult.selected(
          agentId: id,
          message: assist.message,
          handler: handlerAssistant,
        );
      case CreatorIntent.improveText:
        _bridge.openPublishComposer(hint: 'improve');
        final assist = _assistant.improveText(
          rawText: request.text,
          situation: situation,
        );
        return AgentResult.selected(
          agentId: id,
          message: assist.message,
          handler: handlerAssistant,
        );
      case CreatorIntent.analyzeContent:
        final analysis = _analyzer.analyze(
          rawText: request.text,
          situation: situation,
        );
        return AgentResult.selected(
          agentId: id,
          message:
              'Content Analyzer : ${analysis.summary}',
          handler: handlerAnalyzer,
        );
      case CreatorIntent.adviseCreator:
        final assist = _assistant.advise(situation);
        return AgentResult.selected(
          agentId: id,
          message: assist.message,
          handler: handlerAssistant,
        );
      case CreatorIntent.genericCreate:
        _hintUi(situation);
        return AgentResult.selected(
          agentId: id,
          message:
              'Creator Engine prêt. '
              'Je peux proposer une idée, améliorer une description '
              'ou analyser ton contenu FUNET (${situation.contentType}).',
          handler: handlerEngine,
        );
    }
  }

  /// Public for tests — maps utterance → creative intent.
  CreatorIntent resolveIntent(String utterance) {
    final n = _normalize(utterance);
    if (_isIdea(n)) return CreatorIntent.suggestIdea;
    if (_isImprove(n)) return CreatorIntent.improveText;
    if (_isAnalyze(n)) return CreatorIntent.analyzeContent;
    if (_isAdvise(n)) return CreatorIntent.adviseCreator;
    return CreatorIntent.genericCreate;
  }

  void _hintUi(CreatorSituation situation) {
    switch (situation.contentType) {
      case 'flow':
        _bridge.openFlowCreate(hint: situation.creatorGoal);
        return;
      case 'fusion':
        _bridge.openFusionAssist(hint: situation.creatorGoal);
        return;
      default:
        _bridge.openPublishComposer(hint: situation.creatorGoal);
    }
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isIdea(String n) {
    return n.contains('idée de publication') ||
        n.contains('idee de publication') ||
        n.contains('donne moi une idée') ||
        n.contains('donne moi une idee') ||
        n.contains('propose une idée') ||
        n.contains('propose une idee') ||
        n.contains('idée de post') ||
        n.contains('idee de post');
  }

  bool _isImprove(String n) {
    return n.contains('améliore') ||
        n.contains('ameliorer') ||
        n.contains('améliore cette description') ||
        n.contains('améliore ce texte') ||
        n.contains('réécris') ||
        n.contains('reecris');
  }

  bool _isAnalyze(String n) {
    return n.contains('analyse mon contenu') ||
        n.contains('analyser mon contenu') ||
        n.contains('analyse ce texte') ||
        n.contains('analyser ce texte') ||
        (n.contains('mon contenu') &&
            (n.contains('analyse') || n.contains('analyser')));
  }

  bool _isAdvise(String n) {
    return n.contains('conseille') ||
        n.contains('conseil créateur') ||
        n.contains('conseil createur');
  }
}
