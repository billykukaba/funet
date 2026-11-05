/// Why the user wants a visual analysis (Context + authorized Memory).
class VisualSituation {
  const VisualSituation({
    this.purpose = 'understand',
    this.surface = 'flow',
    this.locale = 'fr',
    this.hasImagePayload = false,
    this.forPublication = false,
    this.preferredLanguage,
  });

  /// understand | publish | moderate | fusion
  final String purpose;
  final String surface;
  final String locale;
  final bool hasImagePayload;
  final bool forPublication;
  final String? preferredLanguage;

  VisualSituation copyWith({
    String? purpose,
    String? surface,
    String? locale,
    bool? hasImagePayload,
    bool? forPublication,
    String? preferredLanguage,
  }) {
    return VisualSituation(
      purpose: purpose ?? this.purpose,
      surface: surface ?? this.surface,
      locale: locale ?? this.locale,
      hasImagePayload: hasImagePayload ?? this.hasImagePayload,
      forPublication: forPublication ?? this.forPublication,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }
}

/// Builds visual situation from AgentRequest / Context Manager.
class VisualContext {
  VisualSituation build({
    required String utterance,
    String? screenId,
    String? locale,
    bool allowUserMemory = false,
    String? preferredLanguage,
    bool hasImagePayload = false,
  }) {
    final n = utterance.toLowerCase();
    final forPublication = n.contains('publication') ||
        n.contains('post') ||
        n.contains('publier');
    final forFusion = n.contains('fusion');

    final purpose = forPublication
        ? 'publish'
        : forFusion
            ? 'fusion'
            : n.contains('modér') || n.contains('moder')
                ? 'moderate'
                : 'understand';

    final surface = () {
      final s = (screenId ?? '').toLowerCase();
      if (s.contains('publish') || forPublication) return 'publish';
      if (s.contains('fusion') || forFusion) return 'fusion';
      if (s.contains('flow')) return 'flow';
      return 'flow';
    }();

    return VisualSituation(
      purpose: purpose,
      surface: surface,
      locale: locale ?? 'fr',
      hasImagePayload: hasImagePayload,
      forPublication: forPublication,
      preferredLanguage: allowUserMemory ? preferredLanguage : null,
    );
  }
}
