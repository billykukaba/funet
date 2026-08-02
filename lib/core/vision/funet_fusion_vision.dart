import 'package:flutter/foundation.dart';

/// Capacités Fusion signature — architecture future, limites actuelles inchangées.
enum FunetFusionCapability {
  globalCollaboration,
  multiScreen,
  coHost,
  realtimeReactions,
  pictureInPicture,
  aiDirector,
}

@immutable
class FunetFusionCapabilityState {
  const FunetFusionCapabilityState({
    required this.capability,
    this.enabled = false,
    this.experimental = true,
    this.notes,
  });

  final FunetFusionCapability capability;
  final bool enabled;
  final bool experimental;
  final String? notes;
}

/// Registre des capacités Fusion (tout désactivé côté produit pour l’instant).
abstract final class FunetFusionVision {
  static const registry = <FunetFusionCapabilityState>[
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.globalCollaboration,
      notes: 'Sessions multi-régions — orchestration future',
    ),
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.multiScreen,
      notes: 'Layouts multi-écrans / tablette étendue',
    ),
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.coHost,
      notes: 'Co-animation avec droits partagés',
    ),
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.realtimeReactions,
      notes: 'Réactions live synchronisées',
    ),
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.pictureInPicture,
      notes: 'PiP Web / Android / iOS',
    ),
    FunetFusionCapabilityState(
      capability: FunetFusionCapability.aiDirector,
      notes: 'AI Director — cadrage & highlights (future)',
    ),
  ];

  static bool isEnabled(FunetFusionCapability c) =>
      registry.any((e) => e.capability == c && e.enabled);
}
