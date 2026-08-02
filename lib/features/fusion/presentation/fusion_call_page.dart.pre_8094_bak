import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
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
  late FusionMode _mode;
  bool _micMuted = false;
  bool _camOff = false;

  /// Limites plateforme existantes — mobile 7 · desktop 15.
  static const _maxMobile = 7;
  static const _maxDesktop = 15;

  @override
  void initState() {
    super.initState();
    _mode = widget.mode;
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

  List<String> _visibleParticipants(double width) {
    final max = width >= 700 ? _maxDesktop : _maxMobile;
    final source =
        widget.participants.isEmpty ? const ['NovaPulse'] : widget.participants;
    if (source.length <= max) return List<String>.from(source);
    return source.take(max).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final people = _visibleParticipants(width);
    final showVideo = _mode == FusionMode.video && !_camOff;

    return Scaffold(
      backgroundColor: FunetColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const FunetIcon(FunetSymbols.close),
                    onPressed: () => FunetBackNavigation.pop(context),
                  ),
                  Expanded(
                    child: _ModeTabs(
                      mode: _mode,
                      onChanged: (mode) => setState(() => _mode = mode),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: _FusionParticipantGrid(
                  participants: people,
                  showVideo: showVideo,
                  hostName: people.first,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _RoundControl(
                    icon: _micMuted ? FunetSymbols.micOff : FunetSymbols.mic,
                    active: _micMuted,
                    onTap: () => setState(() => _micMuted = !_micMuted),
                  ),
                  _RoundControl(
                    icon: _camOff
                        ? FunetSymbols.videocamOff
                        : FunetSymbols.videocam,
                    active: _camOff,
                    onTap: () => setState(() => _camOff = !_camOff),
                  ),
                  FloatingActionButton(
                    onPressed: () => FunetBackNavigation.pop(context),
                    backgroundColor: const Color(0xFFFF3B30),
                    elevation: 4,
                    child: const FunetIcon(
                      FunetSymbols.callEnd,
                      color: Colors.white,
                    ),
                  ),
                  _RoundControl(
                    icon: FunetSymbols.groups,
                    onTap: () {},
                  ),
                  _RoundControl(
                    icon: FunetSymbols.moreHoriz,
                    onTap: () {},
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

/// Grille dynamique — tous les participants visibles, sans scroll.
class _FusionParticipantGrid extends StatelessWidget {
  const _FusionParticipantGrid({
    required this.participants,
    required this.showVideo,
    required this.hostName,
  });

  final List<String> participants;
  final bool showVideo;
  final String hostName;

  static ({int cols, int rows}) _bestLayout(
    int count,
    double width,
    double height,
  ) {
    if (count <= 0) return (cols: 1, rows: 1);
    if (count == 1) return (cols: 1, rows: 1);

    final maxCols = width >= 1100
        ? 5
        : width >= 800
            ? 4
            : width >= 520
                ? 3
                : 2;

    var bestCols = 1;
    var bestScore = double.infinity;

    for (var cols = 1; cols <= math.min(count, maxCols); cols++) {
      final rows = (count / cols).ceil();
      final cellW = width / cols;
      final cellH = height / rows;
      if (cellW <= 0 || cellH <= 0) continue;

      final aspect = cellW / cellH;
      final empty = cols * rows - count;
      // Préfère des cases proches d'un ratio vidéo ~1.25, peu de cases vides.
      final score =
          (aspect - 1.25).abs() * 2 + empty * 0.35 + (rows - cols).abs() * 0.08;
      if (score < bestScore) {
        bestScore = score;
        bestCols = cols;
      }
    }

    return (cols: bestCols, rows: (count / bestCols).ceil());
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = participants.length;
        final layout = _bestLayout(
          count,
          constraints.maxWidth,
          constraints.maxHeight,
        );
        final cols = layout.cols;
        final rows = layout.rows;
        final gap = constraints.maxWidth < 480 ? 6.0 : 8.0;

        return Column(
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) SizedBox(height: gap),
              Expanded(
                child: Row(
                  children: [
                    for (var c = 0; c < cols; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            final index = r * cols + c;
                            if (index >= count) {
                              return const SizedBox.shrink();
                            }
                            final name = participants[index];
                            final isHost = name == hostName && index == 0;
                            return _ParticipantFrame(
                              name: name,
                              seed: index,
                              showVideo: showVideo,
                              isHost: isHost,
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.mode, required this.onChanged});

  final FusionMode mode;
  final ValueChanged<FusionMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Tab(
          label: 'Audio',
          selected: mode == FusionMode.vocal,
          onTap: () => onChanged(FusionMode.vocal),
        ),
        const SizedBox(width: 24),
        _Tab(
          label: 'Vidéo',
          selected: mode == FusionMode.video,
          onTap: () => onChanged(FusionMode.video),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color:
                  selected ? FunetColors.cyan : Colors.white.withOpacity(0.55),
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: selected ? 48 : 0,
            decoration: BoxDecoration(
              color: FunetColors.cyan,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantFrame extends StatelessWidget {
  const _ParticipantFrame({
    required this.name,
    required this.seed,
    required this.showVideo,
    this.isHost = false,
  });

  final String name;
  final int seed;
  final bool showVideo;
  final bool isHost;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(isHost ? 16 : 14),
        border: isHost ? Border.all(color: FunetColors.cyan, width: 2.2) : null,
        boxShadow: isHost
            ? [
                BoxShadow(
                  color: FunetColors.cyan.withOpacity(0.35),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(isHost ? 14 : 14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (showVideo)
              Image.network(
                'https://picsum.photos/seed/fusion-grid-$seed/600/400',
                fit: BoxFit.cover,
              )
            else
              ColoredBox(
                color: Colors.white.withOpacity(0.08),
                child: Center(
                  child: CircleAvatar(
                    radius: 28,
                    backgroundImage: NetworkImage(
                      'https://picsum.photos/seed/fusion-avatar-$name/200',
                    ),
                  ),
                ),
              ),
            if (isHost)
              const Positioned(
                top: 8,
                left: 8,
                child: _LiveBadge(),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FunetIcon(
                      FunetSymbols.mic,
                      size: 12,
                      color: FunetColors.cyan,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isHost ? '$name · Organisateur' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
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

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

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

class _RoundControl extends StatelessWidget {
  const _RoundControl({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active
          ? Colors.white.withOpacity(0.14)
          : Colors.white.withOpacity(0.08),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: FunetIcon(
              icon,
              color: active ? FunetColors.cyan : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
