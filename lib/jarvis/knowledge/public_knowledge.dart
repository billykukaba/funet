/// Public facts safe for end users (aligned with Jarvis Public Knowledge Base).
class PublicKnowledge {
  static const refusalInternal =
      'Cette information appartient à la documentation interne de FUNET '
      'et n\'est pas disponible publiquement.';

  String? answerFaq(String? faqKey) {
    switch (faqKey) {
      case 'what_is_funet':
        return 'FUNET est une plateforme permettant aux personnes du monde '
            'entier de partager, découvrir et interagir en temps réel. '
            'FUNET signifie Fusion Internet.';
      case 'what_is_jarvis':
        return 'JARVIS est l\'intelligence artificielle conçue pour accompagner '
            'les utilisateurs dans l\'écosystème FUNET.';
      case 'jarvis_meaning':
        return 'JARVIS signifie Joint Autonomous Responsive Virtual '
            'Intelligence System.';
      default:
        return null;
    }
  }

  String aboutJarvisShort() {
    return 'JARVIS est le cerveau cognitif intégré de FUNET. '
        'Il aide à naviguer et à utiliser la plateforme plus naturellement.';
  }
}
