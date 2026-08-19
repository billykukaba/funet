import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Disposition Fusion Live — 1 / 2 / 3 / N participants, transitions fluides.
class FunetFusionLiveLayout extends StatelessWidget {
  const FunetFusionLiveLayout({
    super.key,
    required this.participants,
    required this.activeIndex,
    required this.tileBuilder,
  });

  final List<String> participants;
  final int activeIndex;
  final Widget Function(BuildContext context, String name, int index, bool primary)
      tileBuilder;

  @override
  Widget build(BuildContext context) {
    final n = participants.length;
    if (n == 0) return const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: FunetMotion.panel,
      switchInCurve: FunetMotion.enterCurve,
      switchOutCurve: FunetMotion.exitCurve,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      child: KeyedSubtree(
        key: ValueKey('fusion-layout-$n-$activeIndex'),
        child: _buildLayout(context, n),
      ),
    );
  }

  Widget _buildLayout(BuildContext context, int n) {
    if (n == 1) {
      return tileBuilder(context, participants[0], 0, true);
    }
    if (n == 2) {
      return Row(
        children: [
          for (var i = 0; i < 2; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: tileBuilder(
                  context,
                  participants[i],
                  i,
                  i == activeIndex,
                ),
              ),
            ),
        ],
      );
    }
    if (n == 3) {
      return Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: tileBuilder(
                context,
                participants[activeIndex],
                activeIndex,
                true,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                for (var i = 0; i < n; i++)
                  if (i != activeIndex)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: tileBuilder(context, participants[i], i, false),
                      ),
                    ),
              ],
            ),
          ),
        ],
      );
    }

    // N > 3 : principal + grille.
    final others = <int>[
      for (var i = 0; i < n; i++)
        if (i != activeIndex) i,
    ];
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: tileBuilder(
              context,
              participants[activeIndex],
              activeIndex,
              true,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: GridView.builder(
            padding: const EdgeInsets.all(3),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: others.length.clamp(0, 6),
            itemBuilder: (context, i) {
              final idx = others[i];
              return tileBuilder(context, participants[idx], idx, false);
            },
          ),
        ),
      ],
    );
  }
}

/// Cadre participant Fusion — accent bleu si principal.
class FunetFusionParticipantTile extends StatelessWidget {
  const FunetFusionParticipantTile({
    super.key,
    required this.name,
    required this.primary,
    this.muted = false,
    this.cameraOff = false,
  });

  final String name;
  final bool primary;
  final bool muted;
  final bool cameraOff;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: FunetMotion.standard,
      curve: FunetMotion.enterCurve,
      decoration: BoxDecoration(
        color: const Color(0xFF12161C),
        borderRadius: BorderRadius.circular(primary ? 16 : 12),
        border: Border.all(
          color: primary
              ? FunetColorRoles.activeIndicator.withOpacity(0.85)
              : Colors.white.withOpacity(0.12),
          width: primary ? 1.6 : 1,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (cameraOff)
            const Center(
              child: Icon(Icons.videocam_off, color: Colors.white38, size: 28),
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A2430),
                    FunetColorRoles.activeIndicator.withOpacity(0.25),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 8,
            bottom: 8,
            right: 8,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: primary ? FontWeight.w700 : FontWeight.w500,
                      fontSize: primary ? 13 : 11,
                    ),
                  ),
                ),
                if (muted)
                  Icon(Icons.mic_off, size: 14, color: Colors.white.withOpacity(0.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
