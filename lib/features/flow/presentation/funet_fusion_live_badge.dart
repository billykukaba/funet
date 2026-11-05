import 'package:flutter/material.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';

/// Point rouge et « EN DIRECT » uniquement si la session locale est [FunetFusionLivePhase.live].
class FunetFusionLiveOnAirBadge extends StatelessWidget {
  const FunetFusionLiveOnAirBadge({super.key, required this.phase});

  final FunetFusionLivePhase? phase;

  @override
  Widget build(BuildContext context) {
    final onAir = phase == FunetFusionLivePhase.live;
    final label = onAir
        ? 'EN DIRECT'
        : switch (phase) {
            null => 'Démonstration',
            FunetFusionLivePhase.preparation => 'Préparation',
            FunetFusionLivePhase.connecting => 'Connexion',
            FunetFusionLivePhase.live => 'EN DIRECT',
            FunetFusionLivePhase.ended => 'Terminé',
            FunetFusionLivePhase.unavailable => 'Indisponible',
            FunetFusionLivePhase.error => 'Erreur',
          };
    return Container(
      key: onAir ? const ValueKey('funet-fusion-live-on-air') : null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onAir)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFFFF3B30),
                shape: BoxShape.circle,
              ),
            ),
          if (onAir) const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
