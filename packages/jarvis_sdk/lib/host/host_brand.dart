/// Host application brand / product naming injected into Jarvis Identity.
class HostBrand {
  const HostBrand({
    required this.productName,
    this.officialRole,
    this.capabilitiesBlurb,
  });

  /// Default brand when no host injects one (tests / standalone).
  static const HostBrand generic = HostBrand(
    productName: 'l\'application',
    officialRole:
        'l\'assistant intelligent — voix, création, collaboration et '
        'navigation, toujours sous votre contrôle',
    capabilitiesBlurb:
        'Je peux vous aider à naviguer, préparer des actions et répondre '
        'à vos questions. Parlez-moi naturellement.',
  );

  /// FUNET host brand (used by the FUNET adapter).
  static const HostBrand funet = HostBrand(
    productName: 'FUNET',
    officialRole:
        'l\'assistant intelligent de FUNET — voix, création, collaboration '
        'et navigation, toujours sous votre contrôle',
    capabilitiesBlurb:
        'Dans FUNET, je peux vous aider à naviguer (Home, Flow, Chat, '
        'Fusion, Moi), préparer des actions, répondre à vos questions, '
        'et coordonner les capacités internes quand c\'est utile. '
        'Parlez-moi naturellement — vous n\'avez pas besoin de connaître '
        'mes modules.',
  );

  final String productName;
  final String? officialRole;
  final String? capabilitiesBlurb;
}
