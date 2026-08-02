import 'package:flutter/foundation.dart';

/// Studio Pro — espace créateur futur dans « Moi ».
enum FunetStudioProModule {
  analytics,
  scheduling,
  brandKit,
  monetization,
  teamSeats,
  assetLibrary,
}

@immutable
class FunetStudioProModuleInfo {
  const FunetStudioProModuleInfo({
    required this.module,
    required this.title,
    required this.blurb,
    this.available = false,
  });

  final FunetStudioProModule module;
  final String title;
  final String blurb;
  final bool available;
}

abstract final class FunetStudioProCatalog {
  static const modules = <FunetStudioProModuleInfo>[
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.analytics,
      title: 'Analytique',
      blurb: 'Performance de vos publications et audiences.',
    ),
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.scheduling,
      title: 'Planification',
      blurb: 'Programmez vos contenus sur plusieurs fuseaux.',
    ),
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.brandKit,
      title: 'Brand Kit',
      blurb: 'Couleurs, logos et templates de marque.',
    ),
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.monetization,
      title: 'Monétisation',
      blurb: 'Outils Premium pour créateurs.',
    ),
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.teamSeats,
      title: 'Équipe',
      blurb: 'Sièges collaborateurs et rôles.',
    ),
    FunetStudioProModuleInfo(
      module: FunetStudioProModule.assetLibrary,
      title: 'Médias',
      blurb: 'Bibliothèque d’assets partagés.',
    ),
  ];

  /// Studio Pro non exposé en production tant que [available] reste false.
  static bool get isProductReady => modules.any((m) => m.available);
}
