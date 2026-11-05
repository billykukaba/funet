import 'package:funet/jarvis/agents/agent_contract.dart';

/// Maps natural-language requests to a specialized agent domain.
class AgentRouter {
  /// Returns the agent id for [utterance], or null if no specialized domain matches.
  JarvisAgentId? route(String utterance) {
    final n = _normalize(utterance);
    if (n.isEmpty) return null;

    if (_isVision(n)) return JarvisAgentId.vision;
    if (_isFusion(n)) return JarvisAgentId.fusion;
    if (_isChat(n)) return JarvisAgentId.chat;
    if (_isDiscover(n)) return JarvisAgentId.discover;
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
        n.contains('au stage') ||
        n.contains('sur le stage') ||
        n.contains('breakout') ||
        n.contains('sous titres') ||
        n.contains('traduction en') ||
        n.contains('active la traduction') ||
        n.contains('partage mon ecran') ||
        n.contains('partage mon écran') ||
        n.contains('lance un sondage') ||
        n.contains('crée une salle') ||
        n.contains('cree une salle') ||
        n.contains('ferme la salle') ||
        (n.contains('déplace') &&
            (n.contains('salle') || n.contains('dans') || n.contains('stage'))) ||
        (n.contains('deplace') &&
            (n.contains('salle') || n.contains('dans') || n.contains('stage'))) ||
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
        n.contains('analyse la communauté') ||
        n.contains('intérêts de la communauté') ||
        n.contains('interets de la communaute');
  }

  bool _isDiscover(String n) {
    return n.contains('découvrir') ||
        n.contains('decouvrir') ||
        n.contains('montre les tendances') ||
        n.contains('ouvre les tendances') ||
        n.contains('ouvre tendances') ||
        n.contains('tendances ia') ||
        n.contains('tendance ia') ||
        n.contains('classement des créateurs') ||
        n.contains('classement des createurs') ||
        n.contains('montre le classement') ||
        n.contains('ouvre le classement') ||
        n.contains('paramètres de découverte') ||
        n.contains('parametres de decouverte') ||
        n.contains('préférences de découverte') ||
        n.contains('preferences de decouverte') ||
        n.contains('aperçu ia') ||
        n.contains('apercu ia') ||
        n.contains('pourquoi cette publication est tendance') ||
        n.contains('plus de contenus comme') ||
        n.contains('ne me montre plus') ||
        n.contains('cherche les contenus') ||
        (n.contains('filtre') && n.contains('ia')) ||
        (n.contains('tendance') &&
            (n.contains('analyse') ||
                n.contains('analyser') ||
                n.contains('pourquoi') ||
                n.contains('montre') ||
                n.contains('ouvre'))) ||
        (n.contains('classement') &&
            (n.contains('montre') ||
                n.contains('ouvre') ||
                n.contains('créateur') ||
                n.contains('createur'))) ||
        (n.contains('publication') &&
            (n.contains('analyse') || n.contains('analyser')) &&
            !n.contains('créer') &&
            !n.contains('creer') &&
            !n.contains('mon contenu'));
  }

  bool _isChat(String n) {
    return n.contains('envoie un message') ||
        n.contains('envoyer un message') ||
        n.contains('ouvre la conversation') ||
        n.contains('ouvrir la conversation') ||
        n.contains('crée un groupe') ||
        n.contains('cree un groupe') ||
        n.contains('cherche dans le chat') ||
        n.contains('trouve le message') ||
        n.contains('ouvre les statuts') ||
        n.contains('accepte l invitation') ||
        n.contains('accepte l\'invitation') ||
        n.contains('appelle ') ||
        n.contains('appel video') ||
        n.contains('appel vidéo') ||
        (n.contains('message') &&
            (n.contains('envoie') ||
                n.contains('répond') ||
                n.contains('repond') ||
                n.contains('supprime') ||
                n.contains('cherche'))) ||
        (n.contains('conversation') &&
            (n.contains('ouvre') || n.contains('résume') || n.contains('resume')));
  }
}
