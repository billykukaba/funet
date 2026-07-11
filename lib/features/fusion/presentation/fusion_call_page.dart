import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

class FusionCallPage extends StatefulWidget {
  const FusionCallPage({
    super.key,
    required this.mode,
    required this.participants,
  });

  final FusionMode mode;
  final List<String> participants;

  static void open(
    BuildContext context, {
    required FusionMode mode,
    required List<String> participants,
  }) {
    openFunetFullscreen(
      context,
      FusionCallPage(mode: mode, participants: participants),
    );
  }

  @override
  State<FusionCallPage> createState() => _FusionCallPageState();
}

class _FusionCallPageState extends State<FusionCallPage> {
  @override
  void initState() {
    super.initState();
    ContextEngine.instance.updateContext(
      fusionCallActive: true,
      fusionCallParticipants: widget.participants,
    );
  }

  @override
  void dispose() {
    ContextEngine.instance.updateContext(clearFusionCall: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final host = widget.participants.first;
    final guests = widget.participants.skip(1).toList();

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => FunetBackNavigation.pop(context),
        ),
        title: Text('Fusion · ${widget.mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}'),
      ),
      body: SafeArea(
        child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: _ParticipantFrame(
                name: host,
                isHost: true,
                seed: 0,
                showVideo: widget.mode == FusionMode.video,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: guests.length <= 2 ? 2 : 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: guests.length,
              itemBuilder: (_, i) {
                return _ParticipantFrame(
                  name: guests[i],
                  seed: i + 1,
                  showVideo: widget.mode == FusionMode.video,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _CallControl(icon: Icons.mic, label: 'Mute'),
                const SizedBox(width: 16),
                FloatingActionButton(
                  onPressed: () => FunetBackNavigation.pop(context),
                  backgroundColor: Colors.redAccent,
                  child: const Icon(Icons.call_end),
                ),
                const SizedBox(width: 16),
                _CallControl(
                  icon: widget.mode == FusionMode.video
                      ? Icons.videocam
                      : Icons.videocam_off,
                  label: 'Cam',
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _ParticipantFrame extends StatelessWidget {
  const _ParticipantFrame({
    required this.name,
    required this.seed,
    this.isHost = false,
    this.showVideo = true,
  });

  final String name;
  final int seed;
  final bool isHost;
  final bool showVideo;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(isHost ? 20 : 14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showVideo)
            Image.network(
              'https://picsum.photos/seed/fusion-call-$seed/800/600',
              fit: BoxFit.cover,
            )
          else
              ColoredBox(color: Colors.white.withOpacity(0.08)),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: isHost
                    ? FunetColors.cyan.withOpacity(0.6)
                    : Colors.white.withOpacity(0.15),
                width: isHost ? 2 : 1,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isHost ? '$name · Host' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isHost ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  color: isHost ? FunetColors.cyan : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: FunetColors.cyan),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
