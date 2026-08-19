import 'package:jarvis_sdk/host/host_brand.dart';

/// Public facts safe for end users — host brand injects product-specific FAQ.
class PublicKnowledge {
  PublicKnowledge({this.brand = HostBrand.generic});

  final HostBrand brand;

  String get refusalInternal =>
      'Cette information appartient à la documentation interne '
      'et n\'est pas disponible publiquement.';

  String? answerFaq(String? faqKey) {
    switch (faqKey) {
      case 'what_is_funet':
        if (brand.productName.toUpperCase() != 'FUNET') return null;
        return 'FUNET est une plateforme permettant aux personnes du monde '
            'entier de partager, découvrir et interagir en temps réel. '
            'FUNET signifie Fusion Internet.';
      case 'what_is_jarvis':
        return 'Je suis Jarvis, ${brand.officialRole ?? 'l\'assistant intelligent'}.';
      case 'jarvis_meaning':
        return 'JARVIS signifie Joint Autonomous Responsive Virtual '
            'Intelligence System.';
      case 'jarvis_capabilities':
        return brand.capabilitiesBlurb ??
            'Je peux vous aider à naviguer, préparer des actions et répondre '
                'à vos questions. Parlez-moi naturellement.';
      default:
        return null;
    }
  }

  String aboutJarvisShort() {
    return 'JARVIS est l\'intelligence autonome intégrée à '
        '${brand.productName}. '
        'Il aide à naviguer et à utiliser la plateforme plus naturellement.';
  }
}
