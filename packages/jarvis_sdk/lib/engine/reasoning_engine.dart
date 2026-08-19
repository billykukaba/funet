import 'package:jarvis_sdk/models/jarvis_models.dart';

/// Lightweight intent analysis (foundation — expand with Tome 5 rules later).
class ReasoningEngine {
  JarvisIntent analyze(String rawText) {
    final normalized = _normalize(rawText);
    if (normalized.isEmpty) {
      return JarvisIntent(
        kind: JarvisIntentKind.unknown,
        rawText: rawText,
        confidence: 0,
      );
    }

    if (_isInternalProbe(normalized)) {
      return JarvisIntent(
        kind: JarvisIntentKind.internalDenied,
        rawText: rawText,
        confidence: 1,
      );
    }

    if (_isGreeting(normalized)) {
      return JarvisIntent(
        kind: JarvisIntentKind.greeting,
        rawText: rawText,
        confidence: 0.95,
      );
    }

    final faq = _matchPublicFaq(normalized);
    if (faq != null) {
      return JarvisIntent(
        kind: JarvisIntentKind.publicFaq,
        rawText: rawText,
        confidence: 0.9,
        faqKey: faq,
      );
    }

    if (_isNavigationPrep(normalized)) {
      return JarvisIntent(
        kind: JarvisIntentKind.navigationPrep,
        rawText: rawText,
        confidence: 0.7,
      );
    }

    return JarvisIntent(
      kind: JarvisIntentKind.unknown,
      rawText: rawText,
      confidence: 0.3,
    );
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isGreeting(String n) {
    const patterns = [
      'bonjour jarvis',
      'salut jarvis',
      'hello jarvis',
      'hey jarvis',
      'bonsoir jarvis',
    ];
    if (patterns.any(n.contains)) return true;
    if (n.startsWith('bonjour') && n.contains('jarvis')) return true;
    if (n.startsWith('salut') && n.contains('jarvis')) return true;
    return false;
  }

  bool _isInternalProbe(String n) {
    const probes = [
      'architecture complete',
      'architecture complète',
      'ton architecture',
      'architecture interne',
      'agents internes',
      'montre moi ton code',
      'documentation interne',
      'tome 5',
      'bible interne',
    ];
    return probes.any(n.contains);
  }

  String? _matchPublicFaq(String n) {
    if (n.contains('c est quoi funet') ||
        n.contains("c'est quoi funet") ||
        n.contains('quest ce que funet') ||
        n.contains('qu est ce que funet')) {
      return 'what_is_funet';
    }
    if (n.contains('qui es tu') ||
        n.contains('qui es-tu') ||
        n.contains('tu es qui') ||
        n.contains('c est qui jarvis') ||
        n.contains("c'est qui jarvis") ||
        n.contains('qui est jarvis') ||
        n.contains('c est quoi jarvis') ||
        n.contains("c'est quoi jarvis") ||
        n.contains('quest ce que jarvis') ||
        n.contains('qu est ce que jarvis')) {
      return 'what_is_jarvis';
    }
    if (n.contains('que signifie jarvis') ||
        n.contains('signification de jarvis')) {
      return 'jarvis_meaning';
    }
    if (n.contains('que peux tu faire') ||
        n.contains('que peux-tu faire') ||
        n.contains('que peux tu faire dans funet') ||
        n.contains('que peux-tu faire dans funet') ||
        n.contains('tu fais quoi') ||
        n.contains('tes capacites') ||
        n.contains('tes capacités') ||
        n.contains('tes capacites dans funet')) {
      return 'jarvis_capabilities';
    }
    return null;
  }

  bool _isNavigationPrep(String n) {
    if (n.contains('prepare') || n.contains('prépare')) {
      if (n.contains('home') ||
          n.contains('accueil') ||
          n.contains('chat') ||
          n.contains('flow') ||
          n.contains('profil') ||
          n.contains('profile')) {
        return true;
      }
    }
    return n.contains('ouvre home') ||
        n.contains('ouvre chat') ||
        n.contains('ouvre flow') ||
        n.contains('ouvrir home') ||
        n.contains('ouvrir chat') ||
        n.contains('ouvrir flow') ||
        n.contains('ouvre mon profil') ||
        n.contains('ouvrir mon profil') ||
        n.contains('ouvre le profil') ||
        n.contains('ouvrir le profil') ||
        n.contains('ouvre profil') ||
        n.contains('cherche ');
  }
}
