import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_badge.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';

/// Visionnage d’un Fusion Live accepté.
///
/// Aucun lecteur n’est créé : FUNET n’a pas de source audiovisuelle
/// pour cette session. L’écran décrit l’état réel et n’appelle pas
/// [FunetFusionLiveSessions.confirmLive].
class FunetFusionLivePreparePage extends StatefulWidget {
  const FunetFusionLivePreparePage({super.key, required this.sessionId});

  final String sessionId;

  static void open(BuildContext context, {required String sessionId}) {
    openFunetFullscreen(
      context,
      FunetFusionLivePreparePage(sessionId: sessionId),
    );
  }

  @override
  State<FunetFusionLivePreparePage> createState() =>
      _FunetFusionLivePreparePageState();
}

class _FunetFusionLivePreparePageState extends State<FunetFusionLivePreparePage> {
  final _sessions = FunetFusionLiveSessions.instance;

  @override
  void initState() {
    super.initState();
    _sessions.addListener(_refresh);
  }

  @override
  void dispose() {
    _sessions.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _leave() => FunetBackNavigation.pop(context);

  @override
  Widget build(BuildContext context) {
    final session = _sessions.byId(widget.sessionId);
    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: FunetColors.textPrimary,
        title: const Text('Fusion Live'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: session == null
              ? _MissingSession(onBack: _leave)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _Stage(session: session)),
                    const SizedBox(height: 16),
                    ..._actions(session),
                  ],
                ),
        ),
      ),
    );
  }

  List<Widget> _actions(FunetFusionLiveSession session) {
    return switch (session.phase) {
      FunetFusionLivePhase.preparation => [
          _PrimaryAction(
            key: const ValueKey('funet-fusion-live-connect'),
            label: 'Démarrer la connexion',
            onPressed: () => _sessions.connect(session.id),
          ),
        ],
      FunetFusionLivePhase.connecting => [
          _PrimaryAction(
            key: const ValueKey('funet-fusion-live-fail'),
            label: 'Signaler l’échec',
            onPressed: () => _sessions.fail(
              session.id,
              'La connexion n’a pas abouti. Aucun flux n’a été ouvert.',
            ),
          ),
          const SizedBox(height: 8),
          _SecondaryAction(
            key: const ValueKey('funet-fusion-live-end'),
            label: 'Terminer',
            onPressed: () => _sessions.end(session.id),
          ),
        ],
      FunetFusionLivePhase.live => [
          _PrimaryAction(
            key: const ValueKey('funet-fusion-live-end'),
            label: 'Terminer le direct',
            onPressed: () => _sessions.end(session.id),
          ),
        ],
      FunetFusionLivePhase.error => [
          _PrimaryAction(
            key: const ValueKey('funet-fusion-live-end'),
            label: 'Fermer la session',
            onPressed: () => _sessions.end(session.id),
          ),
        ],
      FunetFusionLivePhase.ended || FunetFusionLivePhase.unavailable => [
          _SecondaryAction(
            key: const ValueKey('funet-fusion-live-back'),
            label: 'Retour',
            onPressed: _leave,
          ),
        ],
    };
  }
}

class _MissingSession extends StatelessWidget {
  const _MissingSession({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(
          child: _StageMessage(
            icon: FunetSymbols.videocamOff,
            headline: 'Indisponible',
            body: 'Cette session est introuvable.',
          ),
        ),
        const SizedBox(height: 16),
        _SecondaryAction(
          key: const ValueKey('funet-fusion-live-back'),
          label: 'Retour',
          onPressed: onBack,
        ),
      ],
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({required this.session});

  final FunetFusionLiveSession session;

  @override
  Widget build(BuildContext context) {
    final liveWithoutSource = session.phase == FunetFusionLivePhase.live;
    final headline = liveWithoutSource ? 'Direct confirmé' : session.phaseLabel;
    return DecoratedBox(
      key: const ValueKey('funet-fusion-live-stage'),
      decoration: BoxDecoration(
        color: FunetColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FunetColors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!liveWithoutSource)
              FunetFusionLiveOnAirBadge(phase: session.phase),
            if (!liveWithoutSource) const SizedBox(height: 20),
            Icon(
              _iconFor(session.phase),
              size: 36,
              color: FunetColors.primary,
            ),
            const SizedBox(height: 16),
            Text(
              headline,
              key: const ValueKey('funet-fusion-live-phase'),
              style: const TextStyle(
                color: FunetColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              session.hostName.trim().isEmpty ? 'Hôte' : session.hostName,
              style: const TextStyle(
                color: FunetColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Seul l’hôte est identifié. '
              '${FunetFusionLiveSessions.minParticipants} à '
              '${FunetFusionLiveSessions.maxParticipants} places, hôte compris. '
              'La présence des autres personnes n’est pas confirmée.',
              style: TextStyle(
                color: FunetColors.textSecondary,
                height: 1.35,
              ),
            ),
            if (session.demonstration) ...[
              const SizedBox(height: 12),
              const Text(
                'Démonstration locale. Aucune invitation n’est livrée à un autre appareil.',
                style: TextStyle(color: FunetColors.textMuted, height: 1.3),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              _body(session),
              style: const TextStyle(
                color: FunetColors.textSecondary,
                height: 1.4,
                fontSize: 15,
              ),
            ),
            if (liveWithoutSource) ...[
              const SizedBox(height: 16),
              const Text(
                'Flux vidéo indisponible',
                key: ValueKey('funet-fusion-live-no-source'),
                style: TextStyle(
                  color: FunetColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _iconFor(FunetFusionLivePhase phase) {
    return switch (phase) {
      FunetFusionLivePhase.preparation => FunetSymbols.sensors,
      FunetFusionLivePhase.connecting => FunetSymbols.sensors,
      FunetFusionLivePhase.live => FunetSymbols.videocamOff,
      FunetFusionLivePhase.ended => FunetSymbols.close,
      FunetFusionLivePhase.unavailable => FunetSymbols.videocamOff,
      FunetFusionLivePhase.error => FunetSymbols.error,
    };
  }

  String _body(FunetFusionLiveSession session) {
    return switch (session.phase) {
      FunetFusionLivePhase.preparation =>
        'L’invitation est acceptée. La session est en préparation. '
            'Le direct n’a pas commencé et aucune connexion n’est lancée.',
      FunetFusionLivePhase.connecting =>
        'Connexion en cours. La liaison vidéo réelle n’est pas disponible '
            'dans cette version : aucun flux n’est ouvert.',
      FunetFusionLivePhase.live =>
        'La session est confirmée en direct par la source locale. '
            'Aucun flux vidéo n’est disponible. Les participants ne se voient pas '
            'et ne s’entendent pas.',
      FunetFusionLivePhase.ended =>
        'Ce direct est terminé. Il ne se relance pas depuis cet écran.',
      FunetFusionLivePhase.unavailable =>
        'Ce Fusion Live est indisponible.',
      FunetFusionLivePhase.error =>
        session.errorMessage ?? 'La connexion n’a pas abouti.',
    };
  }
}

class _StageMessage extends StatelessWidget {
  const _StageMessage({
    required this.icon,
    required this.headline,
    required this.body,
  });

  final IconData icon;
  final String headline;
  final String body;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('funet-fusion-live-stage'),
      decoration: BoxDecoration(
        color: FunetColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FunetColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: FunetColors.primary),
            const SizedBox(height: 16),
            Text(
              headline,
              key: const ValueKey('funet-fusion-live-phase'),
              style: const TextStyle(
                color: FunetColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(color: FunetColors.textSecondary, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  const _PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: FunetColors.primary,
        foregroundColor: FunetColors.white,
        minimumSize: const Size.fromHeight(48),
      ),
      child: Text(label),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: FunetColors.textPrimary,
        side: const BorderSide(color: FunetColors.borderStrong),
        minimumSize: const Size.fromHeight(48),
      ),
      child: Text(label),
    );
  }
}
