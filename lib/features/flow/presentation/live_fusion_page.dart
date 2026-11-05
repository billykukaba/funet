import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_badge.dart';

/// Aperçu local d’une mosaïque Fusion Live. Ce n’est pas un direct confirmé.
class LiveFusionPage extends StatefulWidget {
  const LiveFusionPage({super.key});

  static void open(BuildContext context) {
    openFunetFullscreen(context, const LiveFusionPage());
  }

  @override
  State<LiveFusionPage> createState() => _LiveFusionPageState();
}

class _LiveFusionPageState extends State<LiveFusionPage> {
  static const _participants = [
    'Organisateur',
    'Sarah',
    'Mike',
    'Emma',
    'Neville',
    'David',
  ];

  @override
  Widget build(BuildContext context) {
    final activeName = _participants.first;
    final others = _participants.skip(1);

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const FunetIcon(FunetSymbols.close),
          onPressed: () => FunetBackNavigation.pop(context),
        ),
        title: const Text('Fusion de Lives'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                'Démonstration',
                style: TextStyle(
                  fontSize: 12,
                  color: FunetColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: _ActiveSpeakerFrame(name: activeName),
              ),
            ),
            Expanded(
              flex: 4,
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 16 / 11,
                ),
                itemCount: others.length,
                itemBuilder: (_, i) => _ParticipantTile(name: others.elementAt(i)),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'Démonstration visuelle. Aucun direct n’est confirmé et aucun flux n’est ouvert.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.3,
                  color: FunetColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveSpeakerFrame extends StatelessWidget {
  const _ActiveSpeakerFrame({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FunetColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FunetColors.border),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            top: 12,
            left: 12,
            child: FunetFusionLiveOnAirBadge(phase: null),
          ),
          Center(
            child: Text(
              name,
              style: const TextStyle(
                color: FunetColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FunetColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FunetColors.border),
      ),
      child: Center(
        child: Text(
          name,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
