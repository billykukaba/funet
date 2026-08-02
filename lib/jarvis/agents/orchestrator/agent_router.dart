import 'package:funet/jarvis/agents/agent_contract.dart';

/// Maps natural-language requests to a specialized agent domain.
class AgentRouter {
  /// Returns the agent id for [utterance], or null if no specialized domain matches.
  JarvisAgentId? route(String utterance) {
    final n = _normalize(utterance);
    if (n.isEmpty) return null;

    if (_isVision(n)) return JarvisAgentId.vision;
    if (_isFusion(n)) return JarvisAgentId.fusion;
    if (_isSocial(n)) return JarvisAgentId.socialKnowledge;
    if (_isCreator(n)) return JarvisAgentId.creator;
    return null;
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isCreator(String n) {
    return n.contains('idée de publication') ||
        n.contains('idee de publication') ||
        n.contains('donne moi une idée') ||
        n.contains('donne moi une idee') ||
        n.contains('améliore cette description') ||
        n.contains('ameliorer cette description') ||
        (n.contains('améliore') && n.contains('description')) ||
        (n.contains('ameliorer') && n.contains('description')) ||
        n.contains('analyse mon contenu') ||
        n.contains('analyser mon contenu') ||
        n.contains('créer une vidéo') ||
        n.contains('creer une video') ||
        n.contains('crée une vidéo') ||
        n.contains('cree une video') ||
        n.contains('aide moi à créer') ||
        n.contains('aide moi a creer') ||
        n.contains('creer une publication') ||
        n.contains('créer une publication') ||
        n.contains('crée une publication') ||
        n.contains('cree une publication') ||
        n.contains('créer un post') ||
        n.contains('creer un post') ||
        (n.contains('publication') &&
            (n.contains('créer') ||
                n.contains('creer') ||
                n.contains('crée') ||
                n.contains('cree') ||
                n.contains('idée') ||
                n.contains('idee'))) ||
        ((n.contains('vidéo') || n.contains('video')) &&
            (n.contains('créer') ||
                n.contains('creer') ||
                n.contains('crée') ||
                n.contains('cree') ||
                n.contains('aide'))) ||
        (n.contains('mon contenu') &&
            (n.contains('analyse') || n.contains('analyser')));
  }

  bool _isVision(String n) {
    return n.contains('analyser une image') ||
        n.contains('analyse une image') ||
        n.contains('analyse cette image') ||
        n.contains('analyser cette image') ||
        n.contains('analyse cette photo') ||
        n.contains('analyser cette photo') ||
        n.contains('aide moi avec cette image') ||
        n.contains('aide-moi avec cette image') ||
        (n.contains('image') &&
            n.contains('publication') &&
            (n.contains('aide') || n.contains('aider'))) ||
        n.contains('accès caméra') ||
        n.contains('acces camera') ||
        n.contains('permission caméra') ||
        n.contains('permission camera') ||
        ((n.contains('caméra') || n.contains('camera')) &&
            (n.contains('accès') ||
                n.contains('acces') ||
                n.contains('permission') ||
                n.contains('autorise'))) ||
        (n.contains('image') &&
            (n.contains('analyse') || n.contains('analyser')));
  }

  bool _isFusion(String n) {
    return n.contains('crée une fusion') ||
        n.contains('cree une fusion') ||
        n.contains('créer une fusion') ||
        n.contains('creer une fusion') ||
        n.contains('lance une fusion') ||
        n.contains('ouvre une fusion') ||
        n.contains('montre les participants') ||
        n.contains('liste des participants') ||
        n.contains('participants de la fusion') ||
        n.contains('résume cette fusion') ||
        n.contains('resume cette fusion') ||
        n.contains('résumer cette fusion') ||
        n.contains('resumer cette fusion') ||
        n.contains('résume la fusion') ||
        n.contains('analyse cette fusion') ||
        (n.contains('fusion') &&
            (n.contains('résume') ||
                n.contains('resume') ||
                n.contains('résumer') ||
                n.contains('notes') ||
                n.contains('crée') ||
                n.contains('cree') ||
                n.contains('créer') ||
                n.contains('creer'))) ||
        (n.contains('participants') &&
            (n.contains('montre') || n.contains('liste') || n.contains('qui')));
  }

  bool _isSocial(String n) {
    return n.contains('contenus sont populaires') ||
        (n.contains('quels contenus') && n.contains('populaires')) ||
        n.contains('sujets sont populaires') ||
        n.contains('sujets populaires') ||
        n.contains('analyse cette publication') ||
        n.contains('analyser cette publication') ||
        n.contains('analyser une tendance') ||
        n.contains('analyse une tendance') ||
        n.contains('analyser une tendance funet') ||
        n.contains('analyse une tendance funet') ||
        n.contains('tendance funet') ||
        (n.contains('tendance') &&
            (n.contains('analyse') ||
                n.contains('analyser') ||
                n.contains('résume') ||
                n.contains('resume'))) ||
        n.contains('classement funet') ||
        n.contains('résume les tendances') ||
        (n.contains('publication') &&
            (n.contains('analyse') || n.contains('analyser')) &&
            !n.contains('créer') &&
            !n.contains('creer') &&
            !n.contains('mon contenu')) ||
        n.contains('analyse la communauté') ||
        n.contains('intérêts de la communauté');
  }
}
