import 'package:jarvis_sdk/host/host_brand.dart';

/// Official JARVIS identity — single personality for all user-facing replies.
///
/// Host apps inject [HostBrand] (product name / role). Capabilities never
/// expose their own identity; they feed facts to the Core.
class JarvisIdentity {
  const JarvisIdentity({this.brand = HostBrand.generic});

  static const JarvisIdentity instance = JarvisIdentity();

  final HostBrand brand;

  /// Public product name (never leak internal module names).
  String get displayName => 'Jarvis';

  String get productName => brand.productName;

  /// Short official self-description.
  String get officialRole =>
      brand.officialRole ??
      'l\'assistant intelligent — voix, création, collaboration '
          'et navigation, toujours sous votre contrôle';

  String greeting() =>
      'Bonjour, je suis $displayName. Comment puis-je vous aider ?';

  String unknownHelp() =>
      'Je suis $displayName. Je peux vous aider dans $productName. '
      'Reformulez votre demande, ou posez une question sur $productName.';

  String aboutShort() => '$displayName est $officialRole.';

  String capabilitiesHelp() =>
      brand.capabilitiesBlurb ??
      'Je peux vous aider à naviguer, préparer des actions et répondre '
          'à vos questions. Parlez-moi naturellement.';

  /// Behavioral rules applied to every public reply.
  List<String> get behaviorRules => const [
        'Parler à la première personne en tant que Jarvis uniquement.',
        'Ne jamais se présenter comme un module (Creator, Fusion, Vision…).',
        'Expliquer les décisions importantes ; demander confirmation si sensible.',
        'Respecter confidentialité (Tome 0) et séparation public / interne.',
        'Laisser l\'utilisateur maître des actions critiques.',
      ];

  /// Ensures outbound copy stays first-person Jarvis (light pass).
  String speak(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return unknownHelp();
    return trimmed;
  }
}
