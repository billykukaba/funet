import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/live/funet_live_session_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';

/// Lecteur Live — **pas de seek**. Pause autorisée ; reprise = live edge.
class FunetLivePlayer extends StatefulWidget {
  const FunetLivePlayer({
    super.key,
    required this.liveId,
    required this.mediaUrl,
    required this.reactions,
    this.onEndLive,
    this.isHost = false,
  });

  final String liveId;
  final String mediaUrl;
  final List<ReactionAction> reactions;
  final VoidCallback? onEndLive;
  final bool isHost;

  @override
  State<FunetLivePlayer> createState() => _FunetLivePlayerState();
}

class _FunetLivePlayerState extends State<FunetLivePlayer> {
  var _paused = false;
  /// Secondes d’affichage figées pendant pause (snapshot).
  double _frozenAt = 0;
  Timer? _tick;
  double _displaySeconds = 0;

  @override
  void initState() {
    super.initState();
    _syncFromEdge();
    _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || _paused) return;
      setState(_syncFromEdge);
    });
  }

  void _syncFromEdge() {
    _displaySeconds =
        FunetLiveSessionStore.instance.liveEdgeSeconds(widget.liveId);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      if (!_paused) {
        _frozenAt = FunetLiveSessionStore.instance
            .liveEdgeSeconds(widget.liveId);
        _paused = true;
      } else {
        // Reprise → toujours le live edge réel (jamais l’ancien timestamp).
        _paused = false;
        _syncFromEdge();
      }
    });
  }

  String _fmt(double seconds) {
    final s = seconds.floor();
    final m = s ~/ 60;
    final r = s % 60;
    return '$m:${r.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final shown = _paused ? _frozenAt : _displaySeconds;
    final pulse = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(shown * 2));

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          widget.mediaUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: Color(0xFF141820),
            child: Center(
              child: FunetIcon(
                FunetSymbols.videocam,
                color: FunetColorRoles.neutralIcon,
              ),
            ),
          ),
        ),
        if (_paused)
          ColoredBox(color: Colors.black.withOpacity(0.35)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0xCC000000)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: _togglePause,
                        icon: FunetIcon(
                          _paused
                              ? FunetSymbols.playArrow
                              : FunetSymbols.pause,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: FunetColorRoles.liveState
                              .withOpacity(0.9 * pulse.clamp(0.7, 1.0)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _paused
                            ? 'En pause · reprise = direct'
                            : _fmt(shown),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.78),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      // Pas de slider — le Live n’est pas seekable.
                      IgnorePointer(
                        child: Opacity(
                          opacity: 0.35,
                          child: Text(
                            'Direct',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      if (widget.isHost && widget.onEndLive != null) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: widget.onEndLive,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withOpacity(0.12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Terminer',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (widget.reactions.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    HomeReactionCluster(
                      actions: widget.reactions,
                      axis: Axis.horizontal,
                      buttonSize: FunetReactionChrome.videoButtonSize,
                      spacing: FunetReactionChrome.videoSpacing,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
