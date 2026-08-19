import 'package:flutter/material.dart';
import 'package:funet/core/call/funet_call_layout.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_feedback.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/fusion_summary_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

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
  late List<String> _participants;
  bool _micMuted = false;
  bool _camOff = false;
  late final DateTime _startedAt;

  /// Limites plateforme — mobile 7 · desktop 15.
  static const _maxMobile = 7;
  static const _maxDesktop = 15;

  static const _invitePool = [
    'SkyRift',
    'OceanRae',
    'Aiko Vibe',
    'Luca Motion',
    'Mila Craft',
    'Billy K.',
    'Kai Storm',
    'Lina Orbit',
    'Rex Pulse',
    'Maya Drift',
    'Jon Vale',
    'Iris Moon',
    'Theo Bright',
    'Sam Cove',
  ];

  @override
  void initState() {
    super.initState();
    _mode = widget.mode;
    _participants = List<String>.from(
      widget.participants.isEmpty
          ? [MockData.currentUser.displayName]
          : widget.participants,
    );
    _startedAt = DateTime.now();
    ContextEngine.instance.updateContext(
      fusionCallActive: true,
      fusionCallParticipants: _participants,
    );
  }

  @override
  void dispose() {
    ContextEngine.instance.updateContext(clearFusionCall: true);
    super.dispose();
  }

  List<String> _visibleParticipants(double width) {
    final max = width >= 700 ? _maxDesktop : _maxMobile;
    if (_participants.length <= max) return List<String>.from(_participants);
    return _participants.take(max).toList();
  }

  void _syncContext() {
    ContextEngine.instance.updateContext(
      fusionCallActive: true,
      fusionCallParticipants: _participants,
    );
  }

  Future<void> _showJarvisFusionAssist() async {
    final elapsed = DateTime.now().difference(_startedAt).inSeconds;
    final participants = [
      for (var i = 0; i < _participants.length; i++)
        {
          'displayName': _participants[i],
          'role': i == 0 ? 'host' : 'participant',
        },
    ];
    final client = JarvisClient();
    await showFunetBottomSheet<void>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          child: FutureBuilder<List<Object?>>(
            future: Future.wait([
              client.fusionAssist(
                userId: MockData.currentUser.id,
                question: 'Hey Jarvis, qui est présent ?',
                mode: _mode == FusionMode.video ? 'video' : 'audio',
                phase: 'live',
                participants: participants,
                durationSeconds: elapsed,
              ),
              client.multilingualTranslate(
                userId: MockData.currentUser.id,
                text: 'Bonjour tout le monde, bienvenue en Fusion.',
                targetLocale: 'en',
                surface: 'fusion',
              ),
            ]),
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: FunetLoader.medium()),
                );
              }
              final list = snap.data ?? const [];
              final fusion = list.isNotEmpty ? list[0] as JarvisFusionAssistResponse? : null;
              final ml = list.length > 1
                  ? list[1] as JarvisMultilingualAssistResponse?
                  : null;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Jarvis Fusion',
                      style: FunetTypography.titleMedium(),
                    ),
                    const SizedBox(height: FunetSpacing.s),
                    Text(
                      fusion?.message ?? 'Indisponible',
                      style: FunetTypography.bodyMedium(
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                    if (fusion != null)
                      for (final s in fusion.suggestions.take(3))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '• $s',
                            style: FunetTypography.bodySmall(),
                          ),
                        ),
                    if (ml != null && ml.success) ...[
                      const SizedBox(height: FunetSpacing.m),
                      Text(
                        'Traduction live',
                        style: FunetTypography.titleSmall(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ml.translatedText ?? ml.message,
                        style: FunetTypography.bodySmall(),
                      ),
                      Text(
                        '${ml.detectedLocale ?? '?'} → ${ml.targetLocale ?? '?'}',
                        style: FunetTypography.labelSmall(
                          color: FunetColorRoles.secondaryText,
                        ),
                      ),
                    ],
                    const SizedBox(height: FunetSpacing.m),
                    FunetButton(
                      label: 'Fermer',
                      variant: FunetButtonVariant.outline,
                      expanded: true,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _leave() {
    final elapsed = DateTime.now().difference(_startedAt);
    Navigator.of(context).pushReplacement(
      FunetFullscreenRoute(
        page: FusionSummaryPage(
          mode: _mode,
          participants: List<String>.from(_participants),
          duration: elapsed,
        ),
      ),
    );
  }

  Future<void> _addPerson() async {
    final available =
        _invitePool.where((n) => !_participants.contains(n)).toList();
    if (available.isEmpty) {
      if (!mounted) return;
      showFunetFeedback(
        context,
        message: 'Tous les contacts sont déjà dans l’appel',
      );
      return;
    }

    final selected = await showFunetBottomSheet<List<String>>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: _AddParticipantSheet(candidates: available),
      ),
    );
    if (selected == null || selected.isEmpty || !mounted) return;

    setState(() {
      for (final name in selected) {
        if (!_participants.contains(name)) _participants.add(name);
      }
    });
    _syncContext();
  }

  Future<void> _openMoreMenu() async {
    final action = await showFunetBottomSheet<_FusionMoreAction>(
      context: context,
      builder: (ctx) {
        return FunetBottomSheetShell(
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FunetSheetHeader(title: 'Fusion'),
                FunetActionTile(
                  icon: FunetSymbols.personAdd,
                  label: 'Ajouter une personne',
                  onTap: () =>
                      Navigator.pop(ctx, _FusionMoreAction.addPerson),
                ),
                FunetActionTile(
                  icon: _mode == FusionMode.video
                      ? FunetSymbols.mic
                      : FunetSymbols.videocam,
                  label: _mode == FusionMode.video
                      ? 'Passer en audio'
                      : 'Passer en vidéo',
                  onTap: () =>
                      Navigator.pop(ctx, _FusionMoreAction.toggleMode),
                ),
                FunetActionTile(
                  icon: _micMuted ? FunetSymbols.mic : FunetSymbols.micOff,
                  label: _micMuted ? 'Activer le micro' : 'Couper le micro',
                  onTap: () =>
                      Navigator.pop(ctx, _FusionMoreAction.toggleMic),
                ),
                FunetActionTile(
                  icon: FunetSymbols.callEnd,
                  label: 'Quitter l’appel',
                  destructive: true,
                  onTap: () => Navigator.pop(ctx, _FusionMoreAction.leave),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;
    switch (action) {
      case _FusionMoreAction.addPerson:
        await _addPerson();
      case _FusionMoreAction.toggleMode:
        setState(() {
          _mode =
              _mode == FusionMode.video ? FusionMode.vocal : FusionMode.video;
        });
      case _FusionMoreAction.toggleMic:
        setState(() => _micMuted = !_micMuted);
      case _FusionMoreAction.leave:
        _leave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final people = _visibleParticipants(width);
    final showVideo = _mode == FusionMode.video && !_camOff;
    final hostName =
        people.isNotEmpty ? people.first : MockData.currentUser.displayName;
    final hostSpeaking = !_micMuted;

    return Scaffold(
      backgroundColor: FunetColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Jarvis Fusion',
                        icon: const FunetIcon(FunetSymbols.graphicEq),
                        onPressed: _showJarvisFusionAssist,
                      ),
                      IconButton(
                        icon: const FunetIcon(FunetSymbols.close),
                        onPressed: _leave,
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
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 88),
                    child: _FusionParticipantGrid(
                      participants: people,
                      showVideo: showVideo,
                      hostName: hostName,
                      hostSpeaking: hostSpeaking,
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _FloatingControls(
                micMuted: _micMuted,
                camOff: _camOff,
                onToggleMic: () => setState(() => _micMuted = !_micMuted),
                onToggleCam: () => setState(() => _camOff = !_camOff),
                onAdd: _addPerson,
                onMore: _openMoreMenu,
                onLeave: _leave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _FusionMoreAction { addPerson, toggleMode, toggleMic, leave }

class _AddParticipantSheet extends StatefulWidget {
  const _AddParticipantSheet({required this.candidates});

  final List<String> candidates;

  @override
  State<_AddParticipantSheet> createState() => _AddParticipantSheetState();
}

class _AddParticipantSheetState extends State<_AddParticipantSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: FunetColorRoles.neutralBorderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ajouter une personne',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.45,
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final name in widget.candidates)
                    CheckboxListTile(
                      value: _selected.contains(name),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(name);
                        } else {
                          _selected.remove(name);
                        }
                      }),
                      title: Text(name),
                      secondary: CircleAvatar(
                        backgroundImage: NetworkImage(
                          'https://picsum.photos/seed/fusion-$name/200',
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                onPressed: _selected.isEmpty
                    ? null
                    : () => Navigator.pop(context, _selected.toList()),
                child: Text(
                  _selected.isEmpty
                      ? 'Sélectionner des contacts'
                      : 'Inviter (${_selected.length})',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grille dynamique — layout selon [FunetCallLayout].
class _FusionParticipantGrid extends StatelessWidget {
  const _FusionParticipantGrid({
    required this.participants,
    required this.showVideo,
    required this.hostName,
    required this.hostSpeaking,
  });

  final List<String> participants;
  final bool showVideo;
  final String hostName;
  final bool hostSpeaking;

  Widget _tile(int index, {bool compact = false}) {
    final name = participants[index];
    final isHost = name == hostName;
    return _ParticipantFrame(
      name: name,
      seed: index,
      showVideo: showVideo,
      isHost: isHost,
      isSpeaking: isHost && hostSpeaking,
      compact: compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = participants.length;
        final layout = FunetCallLayout.resolve(
          participantCount: count,
          width: constraints.maxWidth,
          height: constraints.maxHeight,
        );
        final gap = constraints.maxWidth < 480 ? 6.0 : 8.0;

        if (layout.mode == FunetCallLayoutMode.pipFocus && count >= 2) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _tile(1),
              Positioned(
                left: 12,
                bottom: 12,
                width: constraints.maxWidth < 480
                    ? 108
                    : constraints.maxWidth < 800
                        ? 132
                        : 160,
                height: constraints.maxWidth < 480
                    ? 144
                    : constraints.maxWidth < 800
                        ? 176
                        : 210,
                child: _tile(0, compact: true),
              ),
            ],
          );
        }

        if (layout.mode == FunetCallLayoutMode.gridTwoPlusOne && count == 3) {
          return Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _tile(0)),
                    SizedBox(width: gap),
                    Expanded(child: _tile(1)),
                  ],
                ),
              ),
              SizedBox(height: gap),
              Expanded(child: _tile(2)),
            ],
          );
        }

        final cols = layout.cols;
        final rows = layout.rows;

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
                            return _tile(index);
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
              color: selected
                  ? FunetColorRoles.activeIndicator
                  : FunetColorRoles.inactiveIndicator,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: selected ? 48 : 0,
            decoration: BoxDecoration(
              color: FunetColorRoles.activeIndicator,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantFrame extends StatefulWidget {
  const _ParticipantFrame({
    required this.name,
    required this.seed,
    required this.showVideo,
    this.isHost = false,
    this.isSpeaking = false,
    this.compact = false,
  });

  final String name;
  final int seed;
  final bool showVideo;
  final bool isHost;
  final bool isSpeaking;
  final bool compact;

  @override
  State<_ParticipantFrame> createState() => _ParticipantFrameState();
}

class _ParticipantFrameState extends State<_ParticipantFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: FunetMotion.pulse,
    );
    if (widget.isSpeaking) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _ParticipantFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpeaking == oldWidget.isSpeaking) return;
    if (widget.isSpeaking) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHost = widget.isHost;
    final compact = widget.compact;
    final reduce = FunetMotion.reduce(context);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = widget.isSpeaking && !reduce
            ? 0.22 + (_pulse.value * 0.28)
            : (isHost ? 0.28 : 0.0);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isHost ? 16 : 14),
            border: Border.all(
              color: widget.isSpeaking || isHost
                  ? FunetColorRoles.fusionActiveSpeaker
                  : FunetColorRoles.fusionIdleBorder,
              width: widget.isSpeaking ? 2.4 : (isHost ? 2.0 : 1),
            ),
            boxShadow: glow > 0
                ? [
                    BoxShadow(
                      color: FunetColorRoles.fusionActiveSpeaker
                          .withOpacity(glow),
                      blurRadius: isHost ? 16 : 10,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.showVideo)
              Image.network(
                'https://picsum.photos/seed/fusion-grid-${widget.seed}/600/400',
                fit: BoxFit.cover,
              )
            else
              ColoredBox(
                color: Colors.white.withOpacity(0.08),
                child: Center(
                  child: CircleAvatar(
                    radius: compact ? 22 : 28,
                    backgroundImage: NetworkImage(
                      'https://picsum.photos/seed/fusion-avatar-${widget.name}/200',
                    ),
                  ),
                ),
              ),
            if (isHost && !compact)
              const Positioned(
                top: 8,
                left: 8,
                child: _LiveBadge(),
              ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: EdgeInsets.all(compact ? 4 : 6),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 6 : 8,
                  vertical: compact ? 3 : 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunetIcon(
                      widget.isSpeaking
                          ? FunetSymbols.mic
                          : FunetSymbols.micNone,
                      size: compact ? 10 : 12,
                      color: widget.isSpeaking
                          ? FunetColorRoles.fusionActiveSpeaker
                          : FunetColorRoles.secondaryText,
                    ),
                    SizedBox(width: compact ? 3 : 4),
                    Flexible(
                      child: Text(
                        isHost ? '${widget.name} · Vous' : widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 10 : 11,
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

class _FloatingControls extends StatelessWidget {
  const _FloatingControls({
    required this.micMuted,
    required this.camOff,
    required this.onToggleMic,
    required this.onToggleCam,
    required this.onAdd,
    required this.onMore,
    required this.onLeave,
  });

  final bool micMuted;
  final bool camOff;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCam;
  final VoidCallback onAdd;
  final VoidCallback onMore;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 420;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: narrow ? 10 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: FunetSurfaces.panel.withOpacity(0.92),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: FunetSurfaces.hairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ControlButton(
              icon: micMuted ? FunetSymbols.micOff : FunetSymbols.mic,
              tooltip: micMuted ? 'Activer le micro' : 'Couper le micro',
              active: micMuted,
              onTap: onToggleMic,
            ),
            SizedBox(width: narrow ? 6 : 10),
            _ControlButton(
              icon: camOff ? FunetSymbols.videocamOff : FunetSymbols.videocam,
              tooltip: camOff ? 'Activer la caméra' : 'Couper la caméra',
              active: camOff,
              onTap: onToggleCam,
            ),
            SizedBox(width: narrow ? 6 : 10),
            _ControlButton(
              icon: FunetSymbols.personAdd,
              tooltip: 'Ajouter',
              onTap: onAdd,
            ),
            SizedBox(width: narrow ? 6 : 10),
            _ControlButton(
              icon: FunetSymbols.moreHoriz,
              tooltip: 'Plus',
              onTap: onMore,
            ),
            SizedBox(width: narrow ? 6 : 10),
            _ControlButton(
              icon: FunetSymbols.callEnd,
              tooltip: 'Quitter',
              danger: true,
              onTap: onLeave,
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.active = false,
    this.danger = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool active;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final bg = danger
        ? FunetColorRoles.destructiveAction
        : active
            ? Colors.white.withOpacity(0.16)
            : Colors.white.withOpacity(0.08);
    final fg = danger
        ? Colors.white
        : active
            ? FunetColorRoles.activeIndicator
            : FunetColorRoles.iconPrimary;

    final button = Material(
      color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(child: FunetIcon(icon, color: fg)),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
