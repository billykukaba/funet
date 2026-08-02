import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Fusion de Lives — plusieurs lives publics fusionnés, locuteur actif en grand.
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
    'Lisa',
  ];

  int _activeSpeakerIndex = 0;
  Timer? _speakerTimer;

  @override
  void initState() {
    super.initState();
    _speakerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      setState(() {
        _activeSpeakerIndex = (_activeSpeakerIndex + 1) % _participants.length;
      });
    });
  }

  @override
  void dispose() {
    _speakerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeName = _participants[_activeSpeakerIndex];
    final others = [
      for (var i = 0; i < _participants.length; i++)
        if (i != _activeSpeakerIndex) (name: _participants[i], seed: i),
    ];

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const FunetIcon(FunetSymbols.close),
          onPressed: () => FunetBackNavigation.pop(context),
        ),
        title: const Text('Fusion de Lives'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                '${LiveMockData.liveStreams.length} lives fusionnés',
                style: TextStyle(
                  fontSize: 12,
                  color: FunetColors.cyan.withOpacity(0.9),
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
                itemCount: others.length + 1,
                itemBuilder: (_, i) {
                  if (i == others.length) {
                    return const _MoreParticipantsTile(count: 9);
                  }
                  final entry = others[i];
                  return _ParticipantTile(name: entry.name, seed: entry.seed);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                'Locuteur actif · $activeName (changement automatique)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.6),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FunetColors.cyan, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: FunetColors.cyan.withOpacity(0.45),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://picsum.photos/seed/live-fusion-active-$name/1080/720',
              fit: BoxFit.cover,
            ),
            Positioned(
              top: 12,
              left: 12,
              child: _LiveBadge(),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: const EdgeInsets.all(10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FunetIcon(
                      FunetSymbols.mic,
                      size: 14,
                      color: FunetColors.cyan,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.name, required this.seed});

  final String name;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://picsum.photos/seed/live-fusion-$seed/600/400',
            fit: BoxFit.cover,
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                name,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreParticipantsTile extends StatelessWidget {
  const _MoreParticipantsTile({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      alignment: Alignment.center,
      child: Text(
        '+$count',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 22,
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFFF3B30),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
