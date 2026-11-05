import 'package:funet/omni/models/omni_models.dart';

/// Lightweight intent analysis (foundation — expand with Tome 5 rules later).
class ReasoningEngine {
  OmniIntent analyze(String rawText) {
    final normalized = _normalize(rawText);
    if (normalized.isEmpty) {
      return OmniIntent(
        kind: OmniIntentKind.unknown,
        rawText: rawText,
        confidence: 0,
      );
    }

    if (_isInternalProbe(normalized)) {
      return OmniIntent(
        kind: OmniIntentKind.internalDenied,
        rawText: rawText,
        confidence: 1,
      );
    }

    if (_isGreeting(normalized)) {
      return OmniIntent(
        kind: OmniIntentKind.greeting,
        rawText: rawText,
        confidence: 0.95,
      );
    }

    final faq = _matchPublicFaq(normalized);
    if (faq != null) {
      return OmniIntent(
        kind: OmniIntentKind.publicFaq,
        rawText: rawText,
        confidence: 0.9,
        faqKey: faq,
      );
    }

    if (_isNavigationPrep(normalized)) {
      return OmniIntent(
        kind: OmniIntentKind.navigationPrep,
        rawText: rawText,
        confidence: 0.7,
      );
    }

    return OmniIntent(
      kind: OmniIntentKind.unknown,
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
      'bonjour omni',
      'salut omni',
      'hello omni',
      'hey omni',
      'bonsoir omni',
    ];
    if (patterns.any(n.contains)) return true;
    if (n.startsWith('bonjour') && n.contains('omni')) return true;
    if (n.startsWith('salut') && n.contains('omni')) return true;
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
    if (n.contains('c est quoi omni') ||
        n.contains("c'est quoi omni") ||
        n.contains('qui est omni') ||
        n.contains('quest ce que omni')) {
      return 'what_is_omni';
    }
    if (n.contains('que signifie omni') ||
        n.contains('signification de omni')) {
      return 'omni_meaning';
    }
    return null;
  }

  bool _isNavigationPrep(String n) {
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
