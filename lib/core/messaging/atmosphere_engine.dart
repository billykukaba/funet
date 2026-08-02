/// Atmosphere Engine — détection prudente (locale, non intrusive).
///
/// Ne modifie jamais un message sans accord utilisateur.
library;

enum AtmosphereSignal {
  calm,
  joy,
  confusion,
  tension,
  insultRisk,
  harassmentRisk,
  stress,
  urgency,
  professional,
}

class AtmosphereSuggestion {
  const AtmosphereSuggestion({
    required this.signal,
    required this.message,
    this.calmerAlternative,
  });

  final AtmosphereSignal signal;
  final String message;
  final String? calmerAlternative;
}

abstract class AtmosphereEngine {
  AtmosphereSuggestion? analyzeOutgoing(String text);
}

class LocalAtmosphereEngine implements AtmosphereEngine {
  LocalAtmosphereEngine._();
  static final LocalAtmosphereEngine instance = LocalAtmosphereEngine._();

  static const _risk = [
    'idiot',
    'stupide',
    'connard',
    'salope',
    'nique',
    'kill yourself',
  ];

  @override
  AtmosphereSuggestion? analyzeOutgoing(String text) {
    final lower = text.toLowerCase();
    for (final w in _risk) {
      if (lower.contains(w)) {
        return AtmosphereSuggestion(
          signal: AtmosphereSignal.insultRisk,
          message:
              'Ce message risque d’aggraver la discussion. Voici une version '
              'plus calme qui conserve votre idée.',
          calmerAlternative: 'Je ne suis pas d’accord. Pouvons-nous en parler '
              'calmement ?',
        );
      }
    }
    if (lower.contains('urgent') || lower.contains('immédiat')) {
      return const AtmosphereSuggestion(
        signal: AtmosphereSignal.urgency,
        message: 'Ton urgent détecté — vérifiez avant envoi.',
      );
    }
    return null;
  }
}
