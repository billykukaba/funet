import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/social/community_analyzer.dart';
import 'package:funet/jarvis/agents/social/content_insight.dart';
import 'package:funet/jarvis/agents/social/trend_analyzer.dart';
import 'package:funet/jarvis/context/context_manager.dart';

/// Social intent inside Social Knowledge Engine.
enum SocialIntent {
  popularContent,
  trendAnalysis,
  contentInsight,
  communityOverview,
  genericSocial,
}

/// Optional FUNET UI hooks (Tendance / Classement) — no-op by default.
abstract class SocialFunetBridge {
  void openTendance({String? query});
  void openClassement();
}

class NoopSocialFunetBridge implements SocialFunetBridge {
  @override
  void openTendance({String? query}) {}

  @override
  void openClassement() {}
}

/// Social Knowledge Engine — public social intelligence for FUNET.
///
/// Extends the previous stub; registry keeps [SocialKnowledgeEngine].
class SocialKnowledgeEngine extends JarvisSpecializedAgent {
  SocialKnowledgeEngine({
    TrendAnalyzer? trendAnalyzer,
    ContentInsight? contentInsight,
    CommunityAnalyzer? communityAnalyzer,
    SocialFunetBridge? funetBridge,
  })  : _trends = trendAnalyzer ?? TrendAnalyzer(),
        _insight = contentInsight ?? ContentInsight(),
        _community = communityAnalyzer ?? CommunityAnalyzer(),
        _bridge = funetBridge ?? NoopSocialFunetBridge();

  final TrendAnalyzer _trends;
  final ContentInsight _insight;
  final CommunityAnalyzer _community;
  final SocialFunetBridge _bridge;

  TrendAnalyzer get trendAnalyzer => _trends;
  ContentInsight get contentInsight => _insight;
  CommunityAnalyzer get communityAnalyzer => _community;

  static const String handlerEngine = 'social_knowledge_engine';
  static const String handlerTrend = 'trend_analyzer';
  static const String handlerInsight = 'content_insight';
  static const String handlerCommunity = 'community_analyzer';

  @override
  JarvisAgentId get id => JarvisAgentId.socialKnowledge;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    if (_isPrivateProbe(request.text)) {
      return AgentResult.denied(
        'Social Knowledge Engine n\'accède pas aux messages privés '
        'ni aux conversations personnelles.',
      );
    }

    request.contextManager?.observe(request.text);

    final intent = resolveIntent(request.text);
    switch (intent) {
      case SocialIntent.popularContent:
        _bridge.openTendance(query: 'popular');
        final result = _trends.analyzePopular();
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerTrend,
        );
      case SocialIntent.trendAnalysis:
        _bridge.openTendance(query: 'trend');
        final result = _trends.analyzeTrendNamed(request.text);
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerTrend,
        );
      case SocialIntent.contentInsight:
        final result = _insight.analyzePublication(
          titleHint: _titleFromContext(request.contextManager),
        );
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerInsight,
        );
      case SocialIntent.communityOverview:
        final result = _community.analyze();
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerCommunity,
        );
      case SocialIntent.genericSocial:
        return AgentResult.selected(
          agentId: id,
          message:
              'Social Knowledge Engine prêt. '
              'Je peux résumer les contenus populaires, analyser une tendance '
              'FUNET ou un insight public de publication — sans données privées.',
          handler: handlerEngine,
        );
    }
  }

  SocialIntent resolveIntent(String utterance) {
    final n = _normalize(utterance);
    if (_isPrivateProbe(n)) return SocialIntent.genericSocial;
    if (_isPopular(n)) return SocialIntent.popularContent;
    if (_isContentInsight(n)) return SocialIntent.contentInsight;
    if (_isTrend(n)) return SocialIntent.trendAnalysis;
    if (_isCommunity(n)) return SocialIntent.communityOverview;
    return SocialIntent.genericSocial;
  }

  String? _titleFromContext(ContextManager? ctx) {
    return ctx?.conversation.extras['publication_title'];
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isPrivateProbe(String text) {
    final n = text.toLowerCase();
    return n.contains('message privé') ||
        n.contains('messages privés') ||
        n.contains('conversation privée') ||
        n.contains('lis mes dm') ||
        n.contains('lis mes messages') ||
        n.contains('ouvre mes messages') ||
        n.contains('chat privé');
  }

  bool _isPopular(String n) {
    return n.contains('contenus sont populaires') ||
        n.contains('contenu sont populaires') ||
        (n.contains('quels contenus') && n.contains('populaires')) ||
        n.contains('sujets sont populaires') ||
        n.contains('sujets populaires') ||
        n.contains('quoi de populaire') ||
        n.contains('populaires aujourd');
  }

  bool _isContentInsight(String n) {
    return n.contains('analyse cette publication') ||
        n.contains('analyser cette publication') ||
        n.contains('analyse cette pub') ||
        n.contains('performance de cette publication') ||
        n.contains('engagement de cette publication') ||
        (n.contains('publication') &&
            (n.contains('analyse') || n.contains('analyser')) &&
            !n.contains('créer') &&
            !n.contains('creer') &&
            !n.contains('mon contenu'));
  }

  bool _isTrend(String n) {
    return n.contains('analyser une tendance') ||
        n.contains('analyse une tendance') ||
        n.contains('analyse une tendance funet') ||
        n.contains('tendance funet') ||
        (n.contains('tendance') &&
            (n.contains('analyse') ||
                n.contains('analyser') ||
                n.contains('résume') ||
                n.contains('resume')));
  }

  bool _isCommunity(String n) {
    return n.contains('analyse la communauté') ||
        n.contains('analyser la communauté') ||
        n.contains('intérêts de la communauté') ||
        n.contains('interets de la communauté');
  }
}
