import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/call/funet_call_layout.dart';
import 'package:funet/core/omni/context_engine.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_communication.dart';
import 'package:funet/features/fusion/domain/fusion_role.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';
import 'package:funet/features/fusion/fusion_session_ops_bridge.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/fusion/presentation/fusion_summary_page.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_action_sheet.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_activity_panels.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_communication_panel.dart';
import 'package:funet/features/fusion/presentation/widgets/fusion_management_sheets.dart';
import 'package:funet/omni/agents/fusion/fusion_session_ops.dart';

/// États de connexion **simulés** (pas de réseau / WebRTC).
enum FusionCallConnectionState {
  connecting,
  connected,
  reconnecting,
  disconnected,
}

/// Salle Fusion — expérience visuelle post-Setup (média simulé).
class FusionCallPage extends StatefulWidget {
  const FusionCallPage({
    super.key,
    required this.mode,
    required this.participants,
    this.title,
    this.joinCode,
  });

  final FusionMode mode;
  final List<String> participants;
  final String? title;
  final String? joinCode;

  static void open(
    BuildContext context, {
    required FusionMode mode,
    required List<String> participants,
    String? title,
    String? joinCode,
  }) {
    openFunetFullscreen(
      context,
      FusionCallPage(
        mode: mode,
        participants: participants,
        title: title,
        joinCode: joinCode,
      ),
    );
  }

  @override
  State<FusionCallPage> createState() => _FusionCallPageState();
}

class _FusionCallPageState extends State<FusionCallPage> {
  late FusionMode _mode;
  late FusionSessionController _session;
  FunetLiveFusionSessionOps? _sessionOps;
  late final DateTime _startedAt;
  var _connection = FusionCallConnectionState.connecting;
  String? _activeSpeaker;
  Timer? _speakerTimer;
  Timer? _connectTimer;
  final List<_LiveReaction> _reactions = [];
  int _reactionSeq = 0;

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

  String get _localName => _session.localDisplayName;

  String get _sessionTitle {
    final t = widget.title?.trim();
    if (t != null && t.isNotEmpty) return t;
    return 'Fusion';
  }

  bool get _micMuted => _session.localParticipant?.micMuted ?? false;
  bool get _camOff => _session.localParticipant?.camOff ?? false;

  @override
  void initState() {
    super.initState();
    _mode = widget.mode;
    _session = FusionSessionController(
      localDisplayName: FunetCurrentUserStore.instance.user.displayName,
      seedParticipantNames: widget.participants,
    );
    _session.addListener(_onSessionChanged);
    _sessionOps = FunetLiveFusionSessionOps(_session);
    FusionSessionOpsHost.live = _sessionOps;
    _startedAt = DateTime.now();
    _activeSpeaker = _session.featuredNameInView();
    _syncContext();
    _connectTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _connection = FusionCallConnectionState.connected);
      _startSpeakerSimulation();
    });
  }

  void _onSessionChanged() {
    if (!mounted) return;
    setState(() {});
    _syncContext();
  }

  @override
  void dispose() {
    _speakerTimer?.cancel();
    _connectTimer?.cancel();
    _session.removeListener(_onSessionChanged);
    if (identical(FusionSessionOpsHost.live, _sessionOps)) {
      FusionSessionOpsHost.live = null;
    }
    _session.dispose();
    ContextEngine.instance.updateContext(clearFusionCall: true);
    super.dispose();
  }

  void _startSpeakerSimulation() {
    _speakerTimer?.cancel();
    _speakerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || _connection != FusionCallConnectionState.connected) {
        return;
      }
      final people = _roomPeople();
      if (people.length <= 1) {
        setState(() => _activeSpeaker = _localName);
        return;
      }
      final remotes = people.where((n) => n != _localName).toList();
      if (remotes.isEmpty) return;
      final next = remotes[
          (remotes.indexOf(_activeSpeaker ?? remotes.first) + 1) %
              remotes.length];
      setState(() {
        _activeSpeaker = next;
        // Speaker simulé → focus Stage de la room courante (UI only).
        _session.focusOnStage(next);
      });
    });
  }

  int _participantCap() {
    return FunetCallParticipantLimits.resolve(
      isVideo: _mode == FusionMode.video,
      width: MediaQuery.sizeOf(context).width,
    );
  }

  /// Participants affichés dans la room courante (cap UI, modèle non muté).
  List<String> _roomPeople() {
    final max = _participantCap();
    final names = _session
        .participantsInRoom(_session.viewingRoomId)
        .map((p) => p.displayName)
        .toList();
    if (names.length <= max) return names;
    // Cap d’affichage uniquement — n’expulse personne du modèle.
    final out = <String>[];
    for (final n in names) {
      if (out.length >= max) break;
      out.add(n);
    }
    if (!out.contains(_localName) && names.contains(_localName)) {
      out[out.length - 1] = _localName;
    }
    return out;
  }

  void _syncContext() {
    ContextEngine.instance.updateContext(
      fusionCallActive: true,
      fusionCallParticipants: _session.allParticipantNames,
    );
  }

  void _leave() {
    _speakerTimer?.cancel();
    ContextEngine.instance.updateContext(clearFusionCall: true);
    final elapsed = DateTime.now().difference(_startedAt);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => FusionSummaryPage(
          mode: _mode,
          participants: _session.allParticipantNames,
          duration: elapsed,
        ),
      ),
    );
  }

  void _selectFeatured(int index) {
    final people = _roomPeople();
    if (index < 0 || index >= people.length) return;
    final name = people[index];
    setState(() => _activeSpeaker = name);
    _session.focusOnStage(name);
  }

  void _simulateReconnect() {
    setState(() => _connection = FusionCallConnectionState.reconnecting);
    _speakerTimer?.cancel();
    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _connection = FusionCallConnectionState.connected);
      _startSpeakerSimulation();
    });
  }

  void _simulateDisconnect() {
    _speakerTimer?.cancel();
    setState(() => _connection = FusionCallConnectionState.disconnected);
  }

  Future<void> _addPerson() async {
    final cap = _participantCap();
    final remaining = cap - _session.allParticipants.length;
    if (remaining <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Limite atteinte ($cap participants'
            '${_mode == FusionMode.video ? ' en vidéo' : ' en audio'}).',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final available = _invitePool
        .where((n) => !_session.allParticipantNames.contains(n))
        .toList();
    if (available.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tous les contacts sont déjà dans l’appel'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: FunetColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _AddParticipantSheet(candidates: available),
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    final toAdd = selected.take(remaining).toList();
    _session.addParticipants(toAdd);
    if (toAdd.length < selected.length && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${toAdd.length} ajouté(s) — limite $cap participants.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSessionInfo() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: FunetColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
              mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                Text('Informations Fusion', style: FunetTypography.titleMedium()),
                const SizedBox(height: 12),
                _InfoRow(label: 'Titre', value: _sessionTitle),
                _InfoRow(
                  label: 'Code',
                  value: widget.joinCode?.trim().isNotEmpty == true
                      ? widget.joinCode!
                      : '— (non fourni)',
                ),
                _InfoRow(
                  label: 'Hôte',
                  value: () {
                    for (final p in _session.allParticipants) {
                      if (p.role == FusionRole.host) return p.displayName;
                    }
                    return _localName;
                  }(),
                ),
                _InfoRow(
                  label: 'Participants',
                  value:
                      '${_session.allParticipants.length} / ${_participantCap()}',
                ),
                _InfoRow(label: 'Room', value: _session.viewingRoom.name),
                _InfoRow(
                  label: 'Mode',
                  value: _mode == FusionMode.vocal ? 'Vocal' : 'Vidéo',
                ),
                _InfoRow(
                  label: 'Locuteur',
                  value:
                      'Simulé (timer UI) — pas de détection audio réelle',
                ),
                _InfoRow(
                  label: 'Connexion',
                  value: switch (_connection) {
                    FusionCallConnectionState.connecting => 'Connexion…',
                    FusionCallConnectionState.connected => 'Connecté (simulé)',
                    FusionCallConnectionState.reconnecting => 'Reconnexion…',
                    FusionCallConnectionState.disconnected => 'Interrompue',
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'États réseau / média : simulation UI uniquement.',
                  style: FunetTypography.labelSmall(),
                ),
                const SizedBox(height: 12),
                Row(
                children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _simulateReconnect();
                        },
                        child: const Text('Simuler reconnexion'),
                      ),
                    ),
                    const SizedBox(width: 8),
                  Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _simulateDisconnect();
                        },
                        child: const Text('Simuler coupure'),
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openParticipantsSheet() async {
    await showFusionParticipantManagement(
      context: context,
      session: _session,
      onChanged: () {
        if (mounted) setState(() {});
      },
      onAddPerson: _addPerson,
    );
  }

  Future<void> _openBreakoutRooms() async {
    await showFusionBreakoutRooms(
      context: context,
      session: _session,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  Future<void> _openActions() async {
    await showFusionActionSheet(
      context: context,
      session: _session,
      onChanged: () {
        if (mounted) setState(() {});
      },
      onOpenActivity: _openActivityPanel,
      onReact: _openReactionPicker,
      onOpenCommunication: _openCommunication,
    );
  }

  Future<void> _openCommunication() async {
    await showFusionCommunicationPanel(
      context: context,
      session: _session,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  Future<void> _openActivityPanel() async {
    if (_session.viewingActivity == null) return;
    await showFusionActivityPanel(
      context: context,
      session: _session,
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  Future<void> _openReactionPicker() async {
    if (!_session.canReact) return;
    const reactions = ['👍', '❤️', '👏', '😂', '🎉'];
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: FunetColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
              child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final r in reactions)
                  InkWell(
                    onTap: () => Navigator.pop(ctx, r),
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(r, style: const TextStyle(fontSize: 28)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (chosen == null || !mounted) return;
    _spawnReaction(chosen);
  }

  void _spawnReaction(String emoji) {
    final id = ++_reactionSeq;
    setState(() {
      _reactions.add(_LiveReaction(id: id, emoji: emoji));
    });
    Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _reactions.removeWhere((r) => r.id == id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final people = _roomPeople();
    final count = _session.allParticipants.length;
    final isVideo = _mode == FusionMode.video;
    final showVideo = isVideo && !_camOff;
    final callLayout = FunetCallLayout.resolve(
      participantCount: people.length,
      width: width,
      height: size.height,
      isVideo: isVideo,
    );
    final featured = _session.featuredNameInView();
    final speaking = _activeSpeaker ?? featured;
    // Grande case = locuteur actif (simulé) ; focus Stage suit l’UI.
    final stageName = people.contains(speaking) ? speaking : featured;
    final stageP = _session.participantByName(stageName);
    final stageMic = stageP?.micMuted ?? false;
    final stageCam = stageP?.camOff ?? false;
    final inBreakout = _session.viewingRoomId != FusionRoom.mainId;
    final activity = _session.viewingActivity;
    final shared = _session.viewingSharedContent;
    final stageMode = _session.stageModeInView();
    final micByName = {
      for (final p in _session.participantsInRoom(_session.viewingRoomId))
        p.displayName: p.micMuted,
    };
    final camByName = {
      for (final p in _session.participantsInRoom(_session.viewingRoomId))
        p.displayName: p.camOff,
    };

    Widget stage() {
      if (shared != null &&
          (activity == null || !activity.type.occupiesStage)) {
        return _SharedContentStage(
          content: shared,
          onStop: _session.canManageStage ||
                  shared.owner == _localName
              ? () => _session.stopSharing()
              : null,
        );
      }
      if (activity != null && activity.type.occupiesStage && activity.isActive) {
        return _ActivityStagePreview(
          activity: activity,
          onOpen: _openActivityPanel,
        );
      }
      return _MainStage(
        name: stageName,
        localName: _localName,
        showVideo: showVideo && !(stageName == _localName && _camOff),
        isSpeaking:
            speaking == stageName && !(stageName == _localName && _micMuted),
        micMuted: stageMic,
        camOff: stageCam,
        waiting: people.isEmpty ||
            (people.length <= 1 && !_session.isOnStage(stageName)),
        connection: _connection,
        stageEmpty: people.isNotEmpty &&
            _session.stageNamesIn(_session.viewingRoomId).isEmpty &&
            stageMode == FusionStageContentType.participant,
      );
    }

    Widget rail({required bool vertical}) => _SecondaryRail(
                  participants: people,
          featured: stageName,
          activeSpeaker: speaking,
          localName: _localName,
                  showVideo: showVideo,
          localMicMuted: _micMuted,
          localCamOff: _camOff,
          vertical: vertical,
          onSelect: _selectFeatured,
          stageNames: _session.stageNamesIn(_session.viewingRoomId).toSet(),
          micByName: micByName,
          camByName: camByName,
        );

    Widget secondaryGrid() {
      final others =
          people.where((n) => n != stageName).toList(growable: false);
      return _VideoSecondaryGrid(
        participants: others,
        allParticipants: people,
        activeSpeaker: speaking,
        localName: _localName,
        showVideo: showVideo,
        localMicMuted: _micMuted,
        localCamOff: _camOff,
        onSelect: _selectFeatured,
        micByName: micByName,
        camByName: camByName,
        cols: FunetCallLayout.secondaryGridCols(others.length),
      );
    }

    Widget audioGrid() => _AudioParticipantGrid(
          participants: people,
          activeSpeaker: speaking,
          localName: _localName,
          localMicMuted: _micMuted,
          cols: callLayout.cols,
          onSelect: _selectFeatured,
          micByName: micByName,
          camByName: camByName,
        );

    Widget dispositionBody() {
      switch (callLayout.mode) {
        case FunetCallLayoutMode.audioGrid:
          return audioGrid();
        case FunetCallLayoutMode.speakerSideRail:
          return Row(
            children: [
              Expanded(flex: 3, child: stage()),
              if (people.length > 1) ...[
                const SizedBox(width: 10),
                SizedBox(
                  width: width >= 1100 ? 200 : 168,
                  child: rail(vertical: true),
                ),
              ],
            ],
          );
        case FunetCallLayoutMode.pipFocus:
          return Column(
            children: [
              Expanded(child: stage()),
              if (people.length > 1) ...[
                const SizedBox(height: 8),
                SizedBox(height: 96, child: rail(vertical: false)),
              ],
            ],
          );
        case FunetCallLayoutMode.speakerTopGrid:
          return Column(
            children: [
              Expanded(flex: 5, child: stage()),
              if (people.length > 1) ...[
                const SizedBox(height: 8),
                Expanded(flex: people.length >= 5 ? 4 : 3, child: secondaryGrid()),
              ],
            ],
          );
        case FunetCallLayoutMode.grid:
        case FunetCallLayoutMode.gridTwoPlusOne:
          return Column(
            children: [
              Expanded(child: stage()),
              if (people.length > 1) ...[
                const SizedBox(height: 8),
                Expanded(flex: 2, child: secondaryGrid()),
              ],
            ],
          );
      }
    }

    return Scaffold(
      backgroundColor: FunetColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CallHeader(
                  title: _sessionTitle,
                  roomLabel: _session.viewingRoom.name,
                  inBreakout: inBreakout,
                  participantCount: count,
                  roomParticipantCount: people.length,
                  mode: _mode,
                  connection: _connection,
                  onClose: _leave,
                  onInfo: _showSessionInfo,
                  onBackToMain: inBreakout
                      ? () => _session.leaveBreakoutToMain()
                      : null,
                  onModeChanged: (m) => setState(() => _mode = m),
                ),
                if (_connection == FusionCallConnectionState.reconnecting)
                  const _ReconnectBanner(),
                if (_connection == FusionCallConnectionState.disconnected)
                  _DisconnectBanner(
                    onRetry: () {
                      setState(
                        () => _connection = FusionCallConnectionState.connected,
                      );
                      _startSpeakerSimulation();
                    },
                  ),
                if (activity != null)
                  _ActivityBanner(
                    activity: activity,
                    onOpen: _openActivityPanel,
                    onStop: () => _session.stopActivity(),
                  ),
                _OmniPresenceStrip(
                  presence: _session.omniPresence,
                  enabled: _session.omniEnabledForSession,
                  onTap: _openCommunication,
                ),
                if (_session.latestContextCard != null)
                  _OmniContextCard(
                    event: _session.latestContextCard!,
                    onView: _openCommunication,
                    onDismiss: () =>
                        _session.dismissContextEvent(_session.latestContextCard!.id),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 96),
                    child: dispositionBody(),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_session.captionsActive &&
                      _session.latestCaption != null) ...[
                    _CaptionBar(
                      line: _session.latestCaption!,
                      mode: _session.captionDisplayMode,
                      showSpeaker: _session.showSpeakerInCaptions,
                      textScale: _session.captionTextScale,
                      translationHint: _session.translationActive,
                      serviceState: _session.captionState,
                      onTap: _openCommunication,
                    ),
                    const SizedBox(height: 8),
                  ],
                  _FloatingControls(
                    micMuted: _micMuted,
                    camOff: _camOff,
                    participantCount: count,
                    onToggleMic: () => _session.toggleLocalMic(),
                    onToggleCam: () => _session.toggleLocalCam(),
                    onParticipants: _openParticipantsSheet,
                    onRooms: _openBreakoutRooms,
                    onActions: _openActions,
                    onCommunication: _openCommunication,
                    onInfo: _showSessionInfo,
                    onLeave: _leave,
                  ),
                ],
              ),
            ),
            ...[
              for (final r in _reactions)
                Positioned(
                  left: 24.0 + (r.id % 5) * 48,
                  bottom: 110 + (r.id % 3) * 18,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 200),
                      child: Text(r.emoji, style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                ),
            ],
            if (_connection == FusionCallConnectionState.connecting)
              const _ConnectingOverlay(),
          ],
        ),
      ),
    );
  }
}

class _LiveReaction {
  const _LiveReaction({required this.id, required this.emoji});
  final int id;
  final String emoji;
}

class _CaptionBar extends StatelessWidget {
  const _CaptionBar({
    required this.line,
    required this.mode,
    required this.showSpeaker,
    required this.textScale,
    required this.translationHint,
    required this.serviceState,
    required this.onTap,
  });

  final FusionCaptionLine line;
  final FusionCaptionDisplayMode mode;
  final bool showSpeaker;
  final double textScale;
  final bool translationHint;
  final FusionCaptionServiceState serviceState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    String body;
    switch (mode) {
      case FusionCaptionDisplayMode.original:
        body = line.originalText;
      case FusionCaptionDisplayMode.translated:
        body = line.translatedText ?? line.originalText;
      case FusionCaptionDisplayMode.both:
        final tr = line.translatedText;
        body = (tr != null && tr != line.originalText)
            ? '${line.originalText}\n$tr'
            : line.originalText;
    }

    return Material(
      color: FunetSurfaces.panel.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (showSpeaker)
                    Expanded(
                      child: Text(
                        line.speaker,
                        style: FunetTypography.labelSmall(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else
                    const Spacer(),
                  if (translationHint)
                    Text(
                      'Traduit automatiquement',
                      style: FunetTypography.labelSmall(),
                    ),
                  if (serviceState == FusionCaptionServiceState.paused ||
                      serviceState == FusionCaptionServiceState.reconnecting ||
                      serviceState == FusionCaptionServiceState.error) ...[
                    const SizedBox(width: 8),
                    Text(
                      serviceState.labelFr,
                      style: FunetTypography.labelSmall(),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: FunetTypography.bodyMedium().copyWith(
                  fontSize: 14 * textScale,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OmniPresenceStrip extends StatelessWidget {
  const _OmniPresenceStrip({
    required this.presence,
    required this.enabled,
    required this.onTap,
  });

  final FusionOmniPresenceState presence;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              FunetIcon(
                FunetSymbols.graphicEq,
                size: 16,
                color: enabled
                    ? FunetColorRoles.activeIndicator
                    : FunetColorRoles.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  presence.labelFr,
                  style: FunetTypography.labelSmall(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OmniContextCard extends StatelessWidget {
  const _OmniContextCard({
    required this.event,
    required this.onView,
    required this.onDismiss,
  });

  final FusionContextEvent event;
  final VoidCallback onView;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      child: Material(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('OMNI', style: FunetTypography.labelSmall()),
              const SizedBox(height: 2),
              Text(event.title, style: FunetTypography.bodyMedium()),
              if (event.detail != null) ...[
                const SizedBox(height: 2),
                Text(event.detail!, style: FunetTypography.labelSmall()),
              ],
              Row(
                children: [
                  TextButton(onPressed: onView, child: const Text('Voir')),
                  TextButton(onPressed: onDismiss, child: const Text('Ignorer')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: FunetTypography.labelSmall()),
          ),
          Expanded(child: Text(value, style: FunetTypography.bodyMedium())),
        ],
      ),
    );
  }
}

class _ActivityBanner extends StatelessWidget {
  const _ActivityBanner({
    required this.activity,
    required this.onOpen,
    required this.onStop,
  });

  final FusionActivity activity;
  final VoidCallback onOpen;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FunetColorRoles.neutralSurfaceStrong.withValues(alpha: 0.9),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
          children: [
              Expanded(
                child: Text(
                  '${activity.type.bannerEmoji} ${activity.type.labelFr} — actif',
                  style: FunetTypography.labelSmall(),
                ),
              ),
              TextButton(onPressed: onOpen, child: const Text('Ouvrir')),
              IconButton(
                tooltip: 'Fermer l’activité',
                onPressed: onStop,
                icon: const FunetIcon(FunetSymbols.close, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharedContentStage extends StatelessWidget {
  const _SharedContentStage({required this.content, this.onStop});

  final FusionStageContent content;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final seed = content.previewSeed ?? content.id.hashCode;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FunetSurfaces.hairline),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (content.type == FusionStageContentType.photo ||
              content.type == FusionStageContentType.video ||
              content.type == FusionStageContentType.screen)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                'https://picsum.photos/seed/fusion-share-$seed/900/560',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFF12151A),
                ),
              ),
            )
          else
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FunetIcon(FunetSymbols.attachFile, size: 36),
                  const SizedBox(height: 10),
                  Text(
                    content.title ?? content.labelFr,
                    style: FunetTypography.titleSmall(),
                  ),
                  if (content.subtitle != null)
                    Text(content.subtitle!, style: FunetTypography.labelSmall()),
                ],
              ),
            ),
          Positioned(
            left: 10,
            bottom: 10,
            right: 10,
                child: Row(
                  children: [
                      Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${content.labelFr} · ${content.owner}'
                      '${content.subtitle != null ? ' · ${content.subtitle}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelSmall(),
                    ),
                  ),
                ),
                if (onStop != null) ...[
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onStop,
                    child: const Text('Arrêter'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityStagePreview extends StatelessWidget {
  const _ActivityStagePreview({
    required this.activity,
    required this.onOpen,
  });

  final FusionActivity activity;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FunetSurfaces.hairline),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              activity.type.bannerEmoji,
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 10),
            Text(activity.displayTitle, style: FunetTypography.titleSmall()),
            const SizedBox(height: 6),
            Text(activity.type.labelFr, style: FunetTypography.labelSmall()),
            const SizedBox(height: 14),
            FilledButton(onPressed: onOpen, child: const Text('Ouvrir')),
          ],
        ),
      ),
    );
  }
}


class _CallHeader extends StatelessWidget {
  const _CallHeader({
    required this.title,
    required this.roomLabel,
    required this.inBreakout,
    required this.participantCount,
    required this.roomParticipantCount,
    required this.mode,
    required this.connection,
    required this.onClose,
    required this.onInfo,
    required this.onModeChanged,
    this.onBackToMain,
  });

  final String title;
  final String roomLabel;
  final bool inBreakout;
  final int participantCount;
  final int roomParticipantCount;
  final FusionMode mode;
  final FusionCallConnectionState connection;
  final VoidCallback onClose;
  final VoidCallback onInfo;
  final ValueChanged<FusionMode> onModeChanged;
  final VoidCallback? onBackToMain;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Quitter la Fusion',
            child: IconButton(
              icon: const FunetIcon(FunetSymbols.close),
              onPressed: onClose,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FunetTypography.labelLarge(),
                ),
                const SizedBox(height: 2),
                Text(
                  inBreakout
                      ? 'Fusion · $roomLabel · $roomParticipantCount ici · '
                          '$participantCount total'
                      : '$roomLabel · $participantCount participant'
                          '${participantCount > 1 ? 's' : ''} · '
                          '${mode == FusionMode.vocal ? 'Vocal' : 'Vidéo'}'
                          '${connection == FusionCallConnectionState.connected ? '' : ' · ${connection.name}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FunetTypography.labelSmall(),
                ),
                if (inBreakout && onBackToMain != null)
                  TextButton(
                    onPressed: onBackToMain,
                    child: const Text('Retour à la Fusion principale'),
                  )
                else
                  _ModeTabs(mode: mode, onChanged: onModeChanged),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Informations Fusion',
            child: IconButton(
              icon: const FunetIcon(FunetSymbols.help),
              onPressed: onInfo,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReconnectBanner extends StatelessWidget {
  const _ReconnectBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FunetColorRoles.warningState.withValues(alpha: 0.15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: FunetColorRoles.warningState,
              ),
            ),
            const SizedBox(width: 8),
            Text('Reconnexion…', style: FunetTypography.labelSmall()),
          ],
        ),
      ),
    );
  }
}

class _DisconnectBanner extends StatelessWidget {
  const _DisconnectBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FunetColorRoles.destructiveAction.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Connexion interrompue (simulé)',
                style: FunetTypography.labelSmall(),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}

class _ConnectingOverlay extends StatelessWidget {
  const _ConnectingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.35),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(height: 12),
              Text('Connexion à la Fusion…', style: FunetTypography.bodyMedium()),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainStage extends StatelessWidget {
  const _MainStage({
    required this.name,
    required this.localName,
    required this.showVideo,
    required this.isSpeaking,
    required this.micMuted,
    required this.camOff,
    required this.waiting,
    required this.connection,
    this.stageEmpty = false,
  });

  final String name;
  final String localName;
  final bool showVideo;
  final bool isSpeaking;
  final bool micMuted;
  final bool camOff;
  final bool waiting;
  final FusionCallConnectionState connection;
  final bool stageEmpty;

  @override
  Widget build(BuildContext context) {
    if (stageEmpty && connection == FusionCallConnectionState.connected) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurfaceStrong,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FunetSurfaces.hairline),
        ),
        child: Center(
          child: Text(
            'Personne sur le Stage',
            style: FunetTypography.bodyMedium(),
          ),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: FunetMotion.duration(context, FunetMotion.fast),
      child: _ParticipantFrame(
        // Pas de isSpeaking dans la key → pas de reset flux au changement de locuteur.
        key: ValueKey('stage-$name-$showVideo'),
        name: name,
        seed: name.hashCode,
        showVideo: showVideo && !camOff,
        isHost: name == localName,
        isSpeaking: isSpeaking,
        micMuted: micMuted,
        camOff: camOff,
        waiting: waiting && connection == FusionCallConnectionState.connected,
        large: true,
      ),
    );
  }
}

class _SecondaryRail extends StatelessWidget {
  const _SecondaryRail({
    required this.participants,
    required this.featured,
    required this.activeSpeaker,
    required this.localName,
    required this.showVideo,
    required this.localMicMuted,
    required this.localCamOff,
    required this.vertical,
    required this.onSelect,
    this.stageNames = const {},
    this.micByName = const {},
    this.camByName = const {},
  });

  final List<String> participants;
  final String featured;
  final String activeSpeaker;
  final String localName;
  final bool showVideo;
  final bool localMicMuted;
  final bool localCamOff;
  final bool vertical;
  final ValueChanged<int> onSelect;
  final Set<String> stageNames;
  final Map<String, bool> micByName;
  final Map<String, bool> camByName;

  @override
  Widget build(BuildContext context) {
    final others = <(int, String)>[];
    for (var i = 0; i < participants.length; i++) {
      if (participants[i] != featured) others.add((i, participants[i]));
    }
    if (others.isEmpty) return const SizedBox.shrink();

    final children = [
      for (final entry in others)
        Padding(
          padding: EdgeInsets.only(
            right: vertical ? 0 : 8,
            bottom: vertical ? 8 : 0,
          ),
          child: SizedBox(
            width: vertical ? double.infinity : 120,
            height: vertical ? 96 : double.infinity,
            child: GestureDetector(
              onTap: () => onSelect(entry.$1),
              child: _ParticipantFrame(
                name: entry.$2,
                seed: entry.$2.hashCode,
                showVideo: showVideo &&
                    !(camByName[entry.$2] ??
                        (entry.$2 == localName && localCamOff)),
                isHost: entry.$2 == localName,
                isSpeaking: entry.$2 == activeSpeaker &&
                    !(micByName[entry.$2] ??
                        (entry.$2 == localName && localMicMuted)),
                micMuted: micByName[entry.$2] ??
                    (entry.$2 == localName ? localMicMuted : false),
                camOff: camByName[entry.$2] ??
                    (entry.$2 == localName ? localCamOff : false),
                compact: true,
                selected: stageNames.contains(entry.$2),
              ),
            ),
          ),
        ),
    ];

    if (vertical) {
      return ListView(children: children);
    }
    return ListView(
      scrollDirection: Axis.horizontal,
      children: children,
    );
  }
}

/// Grille secondaire mobile vidéo — uniquement des participants réels (max 2×3).
class _VideoSecondaryGrid extends StatelessWidget {
  const _VideoSecondaryGrid({
    required this.participants,
    required this.allParticipants,
    required this.activeSpeaker,
    required this.localName,
    required this.showVideo,
    required this.localMicMuted,
    required this.localCamOff,
    required this.onSelect,
    required this.micByName,
    required this.camByName,
    required this.cols,
  });

  final List<String> participants;
  final List<String> allParticipants;
  final String activeSpeaker;
  final String localName;
  final bool showVideo;
  final bool localMicMuted;
  final bool localCamOff;
  final ValueChanged<int> onSelect;
  final Map<String, bool> micByName;
  final Map<String, bool> camByName;
  final int cols;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return const SizedBox.shrink();
    final cross = cols.clamp(1, 3);

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cross,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.15,
      ),
      itemCount: participants.length,
      itemBuilder: (context, i) {
        final name = participants[i];
        final index = allParticipants.indexOf(name);
        return GestureDetector(
          onTap: index >= 0 ? () => onSelect(index) : null,
          child: _ParticipantFrame(
            key: ValueKey('grid-$name'),
            name: name,
            seed: name.hashCode,
            showVideo: showVideo &&
                !(camByName[name] ?? (name == localName && localCamOff)),
            isHost: name == localName,
            isSpeaking: name == activeSpeaker &&
                !(micByName[name] ?? (name == localName && localMicMuted)),
            micMuted: micByName[name] ??
                (name == localName ? localMicMuted : false),
            camOff:
                camByName[name] ?? (name == localName ? localCamOff : false),
            compact: true,
          ),
        );
      },
    );
  }
}

/// Grille audio — avatar, nom, micro ; scroll si tous ne tiennent pas.
class _AudioParticipantGrid extends StatelessWidget {
  const _AudioParticipantGrid({
    required this.participants,
    required this.activeSpeaker,
    required this.localName,
    required this.localMicMuted,
    required this.cols,
    required this.onSelect,
    required this.micByName,
    required this.camByName,
  });

  final List<String> participants;
  final String activeSpeaker;
  final String localName;
  final bool localMicMuted;
  final int cols;
  final ValueChanged<int> onSelect;
  final Map<String, bool> micByName;
  final Map<String, bool> camByName;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return const SizedBox.shrink();
    final cross = cols.clamp(1, 4);

    return GridView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cross,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.92,
      ),
      itemCount: participants.length,
      itemBuilder: (context, i) {
        final name = participants[i];
        final muted = micByName[name] ??
            (name == localName ? localMicMuted : false);
        return GestureDetector(
          onTap: () => onSelect(i),
          child: _ParticipantFrame(
            key: ValueKey('audio-$name'),
            name: name,
            seed: name.hashCode,
            showVideo: false,
            isHost: name == localName,
            isSpeaking: name == activeSpeaker && !muted,
            micMuted: muted,
            camOff: camByName[name] ?? false,
            compact: false,
          ),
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
        const SizedBox(width: 20),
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
              fontSize: 14,
              color: selected
                  ? FunetColorRoles.activeIndicator
                  : FunetColorRoles.inactiveIndicator,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 2.5,
            width: selected ? 40 : 0,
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
    super.key,
    required this.name,
    required this.seed,
    required this.showVideo,
    this.isHost = false,
    this.isSpeaking = false,
    this.micMuted = false,
    this.camOff = false,
    this.compact = false,
    this.large = false,
    this.waiting = false,
    this.selected = false,
  });

  final String name;
  final int seed;
  final bool showVideo;
  final bool isHost;
  final bool isSpeaking;
  final bool micMuted;
  final bool camOff;
  final bool compact;
  final bool large;
  final bool waiting;
  final bool selected;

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
      duration: const Duration(milliseconds: 1200),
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
    final reduce = FunetMotion.reduce(context);
    final showMedia = widget.showVideo && !widget.camOff;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        // Bordure idle très fine ; locuteur un peu plus visible — pas de néon.
        final glow = widget.isSpeaking && !reduce
            ? 0.05 + (_pulse.value * 0.06)
            : 0.0;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
      decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.large ? 18 : 14),
            border: Border.all(
              color: widget.isSpeaking
                  ? FunetColorRoles.fusionActiveSpeaker
                      .withValues(alpha: 0.85)
                  : FunetColorRoles.fusionIdleBorder,
              width: widget.isSpeaking ? 1.45 : 0.7,
            ),
            boxShadow: glow > 0
            ? [
                BoxShadow(
                      color: FunetColorRoles.fusionActiveSpeaker
                          .withValues(alpha: glow),
                      blurRadius: 8,
                ),
              ]
            : null,
      ),
          child: child,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.large ? 17 : 13),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (showMedia)
              Image.network(
                'https://picsum.photos/seed/fusion-grid-${widget.seed.abs()}/800/500',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFF12151A),
                ),
              )
            else
              ColoredBox(
                color: FunetColorRoles.neutralSurfaceStrong,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FunetAvatar(
                        imageUrl:
                            'https://picsum.photos/seed/fusion-avatar-${widget.name}/200',
                        size: widget.compact
                            ? 40
                            : (widget.large ? 72 : 56),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          widget.isHost
                              ? '${widget.name} · Vous'
                              : widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: widget.compact ? 11 : 13,
                            fontWeight: FontWeight.w600,
                            color: FunetColorRoles.secondaryText,
                  ),
                ),
              ),
                      if (widget.waiting && widget.large) ...[
                        const SizedBox(height: 12),
                        Text(
                          'En attente des participants…',
                          style: FunetTypography.bodySmall(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (widget.isHost && !widget.compact)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Vous', style: FunetTypography.labelSmall()),
                ),
              ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: EdgeInsets.all(widget.compact ? 4 : 8),
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 6 : 8,
                  vertical: widget.compact ? 3 : 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunetIcon(
                      widget.micMuted
                          ? FunetSymbols.micOff
                          : (widget.isSpeaking
                              ? FunetSymbols.mic
                              : FunetSymbols.micNone),
                      size: widget.compact ? 11 : 13,
                      color: widget.isSpeaking
                          ? FunetColorRoles.fusionActiveSpeaker
                          : FunetColorRoles.secondaryText,
                    ),
                    SizedBox(width: widget.compact ? 3 : 5),
                    Flexible(
                      child: Text(
                        widget.isHost ? '${widget.name} · Vous' : widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: widget.compact ? 10 : 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.camOff) ...[
                      const SizedBox(width: 4),
                      FunetIcon(
                        FunetSymbols.videocamOff,
                        size: widget.compact ? 11 : 13,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ],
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

class _FloatingControls extends StatelessWidget {
  const _FloatingControls({
    required this.micMuted,
    required this.camOff,
    required this.participantCount,
    required this.onToggleMic,
    required this.onToggleCam,
    required this.onParticipants,
    required this.onRooms,
    required this.onActions,
    required this.onCommunication,
    required this.onInfo,
    required this.onLeave,
  });

  final bool micMuted;
  final bool camOff;
  final int participantCount;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCam;
  final VoidCallback onParticipants;
  final VoidCallback onRooms;
  final VoidCallback onActions;
  final VoidCallback onCommunication;
  final VoidCallback onInfo;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 420;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: narrow ? 6 : 12,
          vertical: 10,
        ),
      decoration: BoxDecoration(
          color: FunetSurfaces.panel.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: FunetSurfaces.hairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        // scaleDown : barre complète sur petits écrans (pas de coupe des callbacks).
        child: FittedBox(
          fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
              _ControlButton(
                icon: micMuted ? FunetSymbols.micOff : FunetSymbols.mic,
                tooltip: micMuted ? 'Activer le micro' : 'Couper le micro',
                active: micMuted,
                onTap: onToggleMic,
              ),
              const SizedBox(width: 4),
              _ControlButton(
                icon: camOff ? FunetSymbols.videocamOff : FunetSymbols.videocam,
                tooltip: camOff ? 'Activer la caméra' : 'Couper la caméra',
                active: camOff,
                onTap: onToggleCam,
              ),
              const SizedBox(width: 4),
              _ControlButton(
                icon: FunetSymbols.group,
                tooltip: 'Participants ($participantCount)',
                onTap: onParticipants,
                badge: participantCount > 1 ? '$participantCount' : null,
              ),
              const SizedBox(width: 4),
              _ControlButton(
                icon: FunetSymbols.hub,
                tooltip: 'Breakout Rooms',
                onTap: onRooms,
              ),
              const SizedBox(width: 4),
              _ControlButton(
                icon: FunetSymbols.addCircle,
                tooltip: 'Actions Fusion',
                onTap: onActions,
              ),
              const SizedBox(width: 4),
              _ControlButton(
                icon: FunetSymbols.language,
                tooltip: 'Communication',
                onTap: onCommunication,
              ),
              if (!narrow) ...[
                const SizedBox(width: 4),
                _ControlButton(
                  icon: FunetSymbols.help,
                  tooltip: 'Informations Fusion',
                  onTap: onInfo,
                ),
              ],
              const SizedBox(width: 8),
              _ControlButton(
                icon: FunetSymbols.callEnd,
                tooltip: 'Quitter',
                danger: true,
                onTap: onLeave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.danger = false,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final bool danger;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final bg = danger
        ? FunetColorRoles.destructiveAction
        : active
            ? FunetColorRoles.neutralSurfaceStrong
            : Colors.transparent;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FunetIcon(
              icon,
                    color: danger
                        ? Colors.white
                        : FunetColorRoles.neutralIcon,
                  ),
                  if (badge != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: FunetColors.funetBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ajouter une personne',
                  style: FunetTypography.titleSmall(),
                ),
              ),
            ),
            Flexible(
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
              child: SizedBox(
                width: double.infinity,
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
            ),
          ],
        ),
      ),
    );
  }
}
