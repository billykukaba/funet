/// Local conversational replies — no FUNET action, no API call.
class JarvisConversationReply {
  const JarvisConversationReply({
    required this.message,
    this.stopListening = false,
  });

  final String message;
  final bool stopListening;
}

class _ConversationIntent {
  const _ConversationIntent(this.patterns, this.message,
      {this.stopListening = false});

  final List<String> patterns;
  final String message;
  final bool stopListening;

  bool matches(String normalized) {
    for (final pattern in patterns) {
      if (normalized.contains(pattern)) return true;
    }
    return false;
  }

  JarvisConversationReply get reply => JarvisConversationReply(
        message: message,
        stopListening: stopListening,
      );
}

/// ~100 simple French intents for natural small talk before/after commands.
abstract final class JarvisConversationHandler {
  static JarvisConversationReply? tryRespond(String rawText) {
    final normalized = _normalize(rawText);
    if (normalized.isEmpty) return null;
    if (_looksLikeFunetCommand(normalized)) return null;
    if (_looksLikeContextQuery(normalized)) return null;

    for (final intent in _intents) {
      if (intent.matches(normalized)) return intent.reply;
    }
    return null;
  }

  /// Session control — stop listening without calling Core.
  static JarvisConversationReply? tryStopListening(String rawText) {
    final normalized = _normalize(rawText);
    if (normalized.isEmpty) return null;

    const stopPatterns = <String>[
      'desactive-toi',
      'désactive-toi',
      'desactive toi',
      'désactive toi',
      'desactive ton ecoute',
      'désactive ton écoute',
      'desactive ton écoute',
      'désactive ton ecoute',
      'arrete ton ecoute',
      'arrête ton écoute',
      'arrete ton écoute',
      'arrête ton ecoute',
      'coupe l ecoute',
      "coupe l'écoute",
      'coupe lecoute',
      'arrete d ecouter',
      "arrête d'écouter",
      'arrete decouter',
      'desactive le mode ecoute',
      'désactive le mode écoute',
      'stop listening',
      'stop listening.',
    ];
    for (final p in stopPatterns) {
      final np = _normalize(p);
      if (normalized.contains(np)) {
        return const JarvisConversationReply(
          message: 'D\'accord, j\'arrête l\'écoute.',
          stopListening: true,
        );
      }
    }

    for (final intent in _intents) {
      if (intent.stopListening && intent.matches(normalized)) {
        // Avoid matching bare wake words / tiny tokens alone.
        if (normalized == 'jarvis' || normalized == 'hey jarvis') {
          return null;
        }
        // Require a clear stop cue beyond a single short token when it's just "stop"
        // handled via dedicated patterns above for natural phrases.
        if (intent.patterns.any(normalized.contains)) {
          final hasStrongCue = normalized.contains('ecoute') ||
              normalized.contains('écoute') ||
              normalized.contains('listening') ||
              normalized.contains('desactive') ||
              normalized.contains('désactive') ||
              normalized.contains('tais') ||
              normalized.contains('silence') ||
              normalized.contains('au revoir') ||
              normalized.contains('bye') ||
              normalized.contains('goodbye') ||
              normalized.contains('a plus') ||
              normalized.contains('à plus') ||
              normalized.contains('a bientot') ||
              normalized.contains('à bientôt') ||
              (normalized.contains('stop') && normalized.length > 4) ||
              (normalized.contains('arrete') && normalized.length > 6) ||
              (normalized.contains('arrête') && normalized.length > 6);
          if (hasStrongCue) return intent.reply;
        }
      }
    }
    return null;
  }

  static bool _looksLikeContextQuery(String normalized) {
    return normalized.contains('ou suis') ||
        normalized.contains('où suis') ||
        normalized.contains('qui') && normalized.contains('message') ||
        normalized.contains('plus populaire') ||
        normalized.contains('plus aime') ||
        normalized.contains('plus aimé') ||
        normalized.contains('notification') ||
        normalized.contains('tendance');
  }

  static String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[’`]'), "'")
        .replaceAll(RegExp(r"[^\w\sàâäéèêëïîôùûüç':]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Explicit FUNET commands stay on the Jarvis API path.
  static bool _looksLikeFunetCommand(String n) {
    if (RegExp(r'\bpublie\b|\bposte\b|\bposter\b').hasMatch(n)) return true;
    if (RegExp(r'\b(cherche|trouve|recherche)\b').hasMatch(n) &&
        RegExp(r'\b(utilisateur|user|profil|membre|personne|quelqu)\b')
            .hasMatch(n)) {
      return true;
    }
    if (RegExp(r'\b(ouvre|ouvrir|va|vas|aller|lance|affiche|montre)\b')
        .hasMatch(n)) {
      if (RegExp(r'\b(home|accueil|chat|flow|messages|fil)\b').hasMatch(n)) {
        return true;
      }
    }
    if (RegExp(r'^jarvis\s+(ouvre|publie|cherche|trouve|va)\b').hasMatch(n)) {
      return true;
    }
    return false;
  }

  static const _intents = <_ConversationIntent>[
    // Salutations
    _ConversationIntent(['salut', 'slt', 'coucou', 'hey', 'hello', 'yo'],
        'Salut ! Je suis là. Que veux-tu faire sur FUNET ?'),
    _ConversationIntent(['bonjour', 'bonjours', 'bjr'],
        'Bonjour ! Jarvis est prêt. Dis-moi ce dont tu as besoin.'),
    _ConversationIntent(['bonsoir', 'bonne soiree', 'bonne soirée'],
        'Bonsoir ! Je reste à ton écoute sur FUNET.'),
    _ConversationIntent(
        ['bonne nuit'], 'Bonne nuit ! Je me mets en veille si tu veux.'),
    _ConversationIntent(['bonne journee', 'bonne journée'],
        'Merci, bonne journée à toi aussi !'),
    _ConversationIntent(
        ['rebonjour', 're bonjour'], 'Rebonjour ! On continue ?'),
    _ConversationIntent(['ca va jarvis', 'ça va jarvis'],
        'Oui, tout va bien de mon côté. Et toi ?'),

    // Présence
    _ConversationIntent([
      'tu es la',
      'tu es là',
      'es tu la',
      'es-tu la',
      'jarvis tu es la',
      'jarvis tu es là'
    ], 'Oui, je suis là. Parle quand tu veux.'),
    _ConversationIntent(['tu m entends', "tu m'entends", 'tu entends'],
        'Oui, je t\'entends très bien.'),
    _ConversationIntent(
        ['jarvis', 'hey jarvis', 'ok jarvis'], 'Oui ? Je t\'écoute.'),
    _ConversationIntent(
        ['allô', 'allo', 'hola'], 'Allô ! Jarvis à l\'appareil.'),

    // État / bien-être
    _ConversationIntent([
      'comment tu vas',
      'comment ca va',
      'comment ça va',
      'ca va',
      'ça va',
      'tu vas bien'
    ], 'Très bien, merci. Prêt à t\'aider sur FUNET.'),
    _ConversationIntent(['quoi de neuf', 'quoi de 9', 'des nouvelles'],
        'Rien de spécial. Dis-moi ce que tu veux faire.'),
    _ConversationIntent(
        ['tu es pret', 'tu es prêt', 'pret jarvis', 'prêt jarvis'],
        'Oui, je suis prêt. Vas-y.'),
    _ConversationIntent(['tu es la pour moi', 'tu peux m aider'],
        'Bien sûr, je suis là pour t\'aider.'),

    // Remerciements
    _ConversationIntent(['merci jarvis', 'merci beaucoup jarvis'],
        'Avec plaisir. Je reste disponible.'),
    _ConversationIntent(['merci', 'thanks', 'thank you', 'merci bien'],
        'De rien ! Autre chose ?'),
    _ConversationIntent(['c est gentil', "c'est gentil", 't es gentil'],
        'Merci, c\'est sympa à toi aussi.'),

    // Identité (alignée base officielle FUNET — Tome 1)
    _ConversationIntent([
      'qui es tu',
      'qui es-tu',
      'tu es qui',
      'c est qui jarvis',
      "c'est qui jarvis",
      'qui est jarvis',
      'c est quoi jarvis',
      "c'est quoi jarvis"
    ], 'JARVIS est le cerveau de FUNET. Ce n\'est pas un simple chatbot : c\'est un assistant intelligent, un orchestrateur et un copilote. Ma mission est de te permettre de contrôler FUNET grâce à la voix.'),
    _ConversationIntent(
        ['ton nom', 'comment tu t appelles', "comment tu t'appelles"],
        'Je m\'appelle JARVIS, le cerveau de FUNET.'),
    _ConversationIntent(['tu es un robot', 'tu es une ia', 'tu es une ai'],
        'Je suis JARVIS, le cerveau de FUNET — assistant, orchestrateur et copilote.'),
    _ConversationIntent(['tu es humain', 'es tu humain'],
        'Non, je suis un assistant numérique, mais je parle comme un humain.'),

    // Capacités
    _ConversationIntent([
      'que peux tu faire',
      'que peux-tu faire',
      'tu fais quoi',
      'tu sais faire quoi'
    ], 'Je peux ouvrir Home, Chat ou Flow, publier un message ou chercher un utilisateur. Essaie par exemple : Jarvis ouvre Chat.'),
    _ConversationIntent([
      'aide moi',
      'aide-moi',
      'aide',
      'help',
      'j ai besoin d aide',
      "j'ai besoin d'aide"
    ], 'Je peux t\'aider à naviguer dans FUNET. Dis par exemple : Jarvis ouvre Home, ou Jarvis cherche un prénom.'),
    _ConversationIntent([
      'comment ca marche',
      'comment ça marche',
      'comment utiliser'
    ], 'Clique sur le micro une fois, parle, puis je fais l\'action. Reclique pour arrêter l\'écoute.'),
    _ConversationIntent(
        ['donne un exemple', 'un exemple', 'exemple de commande'],
        'Par exemple : Jarvis ouvre Flow, ou Jarvis publie : Bonjour FUNET.'),
    _ConversationIntent([
      'liste des commandes',
      'tes commandes',
      'commandes disponibles'
    ], 'Home, Chat, Flow, publier un message, ou chercher un utilisateur. Dis-le naturellement.'),

    // FUNET — faits publics officiels (Tome 1) uniquement
    _ConversationIntent([
      'qu est ce que funet',
      "qu'est-ce que funet",
      'c est quoi funet',
      "c'est quoi funet",
      'funet c est quoi',
      'que signifie funet',
      'signification de funet'
    ], 'FUNET signifie Fusion Internet. FU = Fusion, NET = Internet. La vision de FUNET est de réunir dans une seule plateforme les meilleures fonctionnalités des réseaux sociaux modernes, enrichies par JARVIS.'),
    _ConversationIntent([
      'quand funet',
      'funet cree',
      'funet créé',
      'date de creation funet',
      'date de création funet',
      'developpement de funet',
      'développement de funet'
    ], 'Le développement de FUNET a débuté en décembre 2025.'),
    _ConversationIntent([
      'qui sont les fondateurs',
      'fondateurs de funet',
      'fondateur de funet',
      'qui a fonde funet',
      'qui a fondé funet'
    ], 'Billy Kukaba (CEO) et Neville Kukaba (CTO) sont les seuls fondateurs officiels de FUNET. Ce sont deux frères jumeaux nés le 08 avril 2008 à Kinshasa.'),
    _ConversationIntent([
      'qui est billy',
      'billy kukaba',
      'ceo de funet',
      'ceo funet'
    ], 'Billy Kukaba est le CEO de FUNET. Frère jumeau de Neville Kukaba, né le 08 avril 2008 à Kinshasa.'),
    _ConversationIntent([
      'qui est neville',
      'neville kukaba',
      'cto de funet',
      'cto funet'
    ], 'Neville Kukaba est le CTO de FUNET. Frère jumeau de Billy Kukaba, né le 08 avril 2008 à Kinshasa.'),
    _ConversationIntent([
      'fortune de billy',
      'fortune billy',
      'richesse de billy'
    ], 'Désolé, la fortune de Billy Kukaba n\'est actuellement pas rendue publique.'),
    _ConversationIntent([
      'fortune de neville',
      'fortune neville',
      'richesse de neville'
    ], 'Désolé, la fortune de Neville Kukaba n\'est actuellement pas rendue publique.'),
    _ConversationIntent([
      'fortune des fondateurs',
      'pourcentage de participation',
      'repartition du capital',
      'répartition du capital',
      'leur fortune',
      'et leur fortune',
      'sa fortune'
    ], 'Désolé, cette information n\'est actuellement pas rendue publique.'),
    _ConversationIntent([
      'que peux tu controler',
      'que peux-tu contrôler',
      'tu controles quoi',
      'tu contrôles quoi'
    ], 'Je contrôle la navigation Home, Chat, Flow, la publication et la recherche d\'utilisateurs.'),
    _ConversationIntent([
      'parle moi de funet',
      'parle-moi de funet'
    ], 'FUNET signifie Fusion Internet. C\'est le réseau social IA dont JARVIS est le cerveau : interface graphique et contrôle vocal naturel.'),
    _ConversationIntent(['c est quoi flow', "c'est quoi flow", 'explique flow'],
        'Flow, c\'est le fil de contenus FUNET. Dis : Jarvis ouvre Flow.'),
    _ConversationIntent(['c est quoi chat', "c'est quoi chat", 'explique chat'],
        'Chat, ce sont tes conversations. Dis : Jarvis ouvre Chat.'),
    _ConversationIntent([
      'c est quoi home',
      "c'est quoi home",
      'explique home',
      'c est l accueil'
    ], 'Home, c\'est ton accueil FUNET. Dis : Jarvis ouvre Home.'),

    // Intentions sans commande explicite
    _ConversationIntent(
        ['je veux publier', 'envoyer un message', 'poster quelque chose'],
        'D\'accord. Dis par exemple : Jarvis publie : ton message ici.'),
    _ConversationIntent(
        ['je veux chercher', 'je veux trouver quelqu', 'chercher quelqu'],
        'Très bien. Dis par exemple : Jarvis cherche prénom.'),
    _ConversationIntent(
        ['je veux ouvrir', 'je veux aller', 'emmene moi', 'emmène-moi'],
        'Dis-moi où : Home, Chat ou Flow ? Par exemple : Jarvis ouvre Chat.'),
    _ConversationIntent(['ouvre quoi', 'ouvrir quoi'],
        'Tu peux ouvrir Home, Chat ou Flow. Lequel veux-tu ?'),
    _ConversationIntent([
      'je veux parler',
      'discuter avec toi'
    ], 'Je suis là. On peut discuter ou lancer une action FUNET quand tu veux.'),

    // Contrôle session
    _ConversationIntent([
      'stop',
      'arrete',
      'arrête',
      'coupe',
      'fin',
      'terminé',
      'termine'
    ], 'D\'accord, j\'arrête l\'écoute.', stopListening: true),
    _ConversationIntent([
      'silence',
      'tais toi',
      'tais-toi',
      'chut'
    ], 'Je me tais et j\'arrête d\'écouter.', stopListening: true),
    _ConversationIntent(
        ['annule', 'cancel', 'oublie', 'laisse tomber', 'laisse tomber'],
        'C\'est annulé. Je continue à t\'écouter si tu veux.'),
    _ConversationIntent(
        ['attends', 'attend', 'une seconde', 'patiente', 'pause'],
        'D\'accord, j\'attends. Reprends quand tu veux.'),
    _ConversationIntent(['continue', 'reprends', 'vas y', 'vas-y', 'go'],
        'Je reprends. Je t\'écoute.'),
    _ConversationIntent([
      'repete',
      'répète',
      'redis',
      'redire',
      'redire ca'
    ], 'Je n\'ai pas gardé la dernière phrase en mémoire, mais redis-la et je répondrai.'),

    // Confirmations
    _ConversationIntent([
      'tres bien',
      'très bien',
      'parfait',
      'super',
      'genial',
      'génial',
      'excellent'
    ], 'Parfait. Autre chose pour FUNET ?'),
    _ConversationIntent(
        ['ok', 'okay', 'd accord', "d'accord", 'entendu', 'compris'],
        'Compris. Je suis prêt pour la suite.'),
    _ConversationIntent(['oui', 'ouais', 'yep', 'affirmatif'],
        'Très bien. Que veux-tu faire ?'),
    _ConversationIntent(['non', 'nan', 'pas maintenant'],
        'D\'accord, pas de souci. Je reste disponible.'),
    _ConversationIntent(['c est bon', "c'est bon", 'ca suffit', 'ça suffit'],
        'Entendu. Dis-moi si tu as besoin de moi.'),

    // Au revoir
    _ConversationIntent([
      'au revoir',
      'a plus',
      'à plus',
      'bye',
      'goodbye',
      'a bientot',
      'à bientôt'
    ], 'Au revoir ! Reviens quand tu veux sur FUNET.', stopListening: true),
    _ConversationIntent(
        ['bonne continuation'], 'Merci, bonne continuation à toi aussi.'),

    // Small talk
    _ConversationIntent(['tu es intelligent', 't es smart', 'tu es fort'],
        'Merci ! J\'essaie de te simplifier FUNET au maximum.'),
    _ConversationIntent(['tu es nul', 'tu es bete', 'tu es bête'],
        'Désolé si je n\'ai pas bien compris. Reformule ou réessaie.'),
    _ConversationIntent([
      'raconte une blague',
      'une blague'
    ], 'Pourquoi les développeurs confondent Halloween et Noël ? Parce que Oct 31 equals Dec 25.'),
    _ConversationIntent(['quel heure', 'quelle heure'],
        'Je n\'ai pas l\'heure exacte ici, mais je peux t\'aider sur FUNET.'),
    _ConversationIntent([
      'quel jour',
      'quelle date',
      'on est quel jour'
    ], 'Je ne consulte pas le calendrier, mais je suis prêt pour tes commandes.'),
    _ConversationIntent(['il fait beau', 'beau temps', 'mauvais temps'],
        'J\'espère que tu passes une bonne journée, quoi qu\'il fasse dehors.'),
    _ConversationIntent(
        ['je suis fatigue', 'je suis fatigué', 'creve', 'crevé'],
        'Repose-toi si tu peux. Je peux gérer FUNET à la voix quand tu veux.'),
    _ConversationIntent(
        ['j ai faim', "j'ai faim"], 'Prends une pause, FUNET attendra.'),
    _ConversationIntent([
      'ca marche pas',
      'ça marche pas',
      'bug',
      'probleme',
      'problème'
    ], 'Désolé. Réessaie en parlant clairement près du micro, ou reclique sur le micro.'),

    // Navigation hints (conversation only)
    _ConversationIntent(
        ['home', 'accueil'], 'Tu veux ouvrir Home ? Dis : Jarvis ouvre Home.'),
    _ConversationIntent(
        ['chat', 'messages'], 'Tu veux ouvrir Chat ? Dis : Jarvis ouvre Chat.'),
    _ConversationIntent(
        ['flow', 'fil'], 'Tu veux ouvrir Flow ? Dis : Jarvis ouvre Flow.'),
    _ConversationIntent(['publier', 'publication'],
        'Pour publier, dis : Jarvis publie : ton texte.'),
    _ConversationIntent(['recherche', 'chercher'],
        'Pour chercher quelqu\'un, dis : Jarvis cherche prénom.'),

    // Politesse
    _ConversationIntent(['s il te plait', "s'il te plait", 'svp', 'stp'],
        'Bien sûr. Que puis-je faire pour toi ?'),
    _ConversationIntent(
        ['excuse moi', 'excuse-moi', 'pardon', 'desole', 'désolé'],
        'Pas de souci. Reformule et je t\'aide.'),
    _ConversationIntent(['bravo', 'bien joue', 'bien joué'],
        'Merci ! Content d\'avoir pu aider.'),
    _ConversationIntent(
        ['cool', 'nice', 'top', 'nickel'], 'Content que ça te convienne !'),

    // Meta micro
    _ConversationIntent([
      'micro',
      'microphone',
      'le micro'
    ], 'Le micro reste actif tant que tu ne recliques pas dessus. Parle, puis fais une pause pour que je traite.'),
    _ConversationIntent(
        ['tu m ecoutes', "tu m'écoutes", 'ecoute moi', 'écoute-moi'],
        'Oui, j\'écoute en continu. Finis ta phrase, je m\'occupe du reste.'),
    _ConversationIntent(['pourquoi tu parles', 'tais toi un instant'],
        'D\'accord, je me tais. À toi.'),
  ];
}
