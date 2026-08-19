import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';

/// Lecteur vocal premium FUNET — waveform central, lecture simulée.
class FunetVoicePlayer extends StatefulWidget {
  const FunetVoicePlayer({
    super.key,
    required this.duration,
    this.darkText = false,
    this.compact = false,
    this.seed = 0,
    this.transcript,
    this.initialListened = false,
    this.showUnreadDot = true,
    this.onListened,
  });

  final Duration duration;
  final bool darkText;
  final bool compact;
  final int seed;
  final String? transcript;
  final bool initialListened;
  final bool showUnreadDot;
  final VoidCallback? onListened;

  @override
  State<FunetVoicePlayer> createState() => _FunetVoicePlayerState();
}

class _FunetVoicePlayerState extends State<FunetVoicePlayer>
    with SingleTickerProviderStateMixin {
  var _playing = false;
  var _speed = 1.0;
  var _progress = 0.0;
  late var _listened = widget.initialListened;
  AnimationController? _progressCtrl;

  static const _speeds = [1.0, 1.25, 1.5, 2.0];

  /// Un seul vocal en lecture à la fois.
  static _FunetVoicePlayerState? _active;

  @override
  void dispose() {
    if (_active == this) _active = null;
    _progressCtrl?.dispose();
    super.dispose();
  }

  Duration get _total {
    if (widget.duration.inMilliseconds <= 0) {
      return const Duration(seconds: 8);
    }
    return widget.duration;
  }

  void _stopLocal({bool resetProgress = false}) {
    _progressCtrl?.stop();
    if (!mounted) return;
    setState(() {
      _playing = false;
      if (resetProgress) _progress = 0;
    });
  }

  void _claimExclusive() {
    final previous = _active;
    if (previous != null && previous != this) {
      previous._stopLocal();
    }
    _active = this;
  }

  void _togglePlay() {
    if (_playing) {
      _stopLocal();
      if (_active == this) _active = null;
      return;
    }

    _claimExclusive();
    _progressCtrl?.dispose();
    final ms = (_total.inMilliseconds / _speed).round().clamp(400, 120000);
    final from = _progress.clamp(0.0, 0.99);
    _progressCtrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ms),
    )
      ..addListener(() {
        if (!mounted) return;
        setState(() => _progress = _progressCtrl!.value);
      })
      ..addStatusListener((s) {
        if (s != AnimationStatus.completed || !mounted) return;
        setState(() {
          _playing = false;
          _progress = 0;
          if (!_listened) {
            _listened = true;
            widget.onListened?.call();
          }
        });
        if (_active == this) _active = null;
      });

    if (FunetMotion.reduce(context)) {
      _progressCtrl?.dispose();
      _progressCtrl = null;
      setState(() {
        _playing = false;
        _progress = 0;
        if (!_listened) {
          _listened = true;
          widget.onListened?.call();
        }
      });
      if (_active == this) _active = null;
      return;
    }

    setState(() => _playing = true);
    _progressCtrl!.forward(from: from);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    const accent = FunetColorRoles.activeIndicator;
    final muted = widget.darkText
        ? Colors.black.withOpacity(0.55)
        : Colors.white.withOpacity(0.72);
    final strong = widget.darkText ? const Color(0xFF0E1216) : Colors.white;
    final waveIdle = widget.darkText
        ? Colors.black.withOpacity(0.22)
        : Colors.white.withOpacity(0.28);
    final waveActive =
        _listened || _playing ? accent : strong.withOpacity(0.88);
    final btnBg = _playing
        ? accent.withOpacity(widget.darkText ? 0.18 : 0.28)
        : (widget.darkText
            ? Colors.black.withOpacity(0.08)
            : Colors.white.withOpacity(0.18));
    final current =
        Duration(milliseconds: (_total.inMilliseconds * _progress).round());
    final waveH = widget.compact ? 28.0 : 34.0;
    final btnSize = widget.compact ? 36.0 : 40.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Semantics(
              button: true,
              label: _playing ? 'Pause' : 'Lire le message vocal',
              child: Material(
                color: btnBg,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _togglePlay,
                  child: SizedBox(
                    width: btnSize,
                    height: btnSize,
                    child: Center(
                      child: FunetIcon(
                        _playing ? FunetSymbols.pause : FunetSymbols.playArrow,
                        size: widget.compact ? 18 : 20,
                        color: _playing ? accent : strong,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: waveH,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: FunetWaveformPainter(
                        progress: _progress,
                        playing: _playing,
                        seed: widget.seed,
                        activeColor: waveActive,
                        idleColor: waveIdle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        _playing || _progress > 0
                            ? '${_fmt(current)} / ${_fmt(_total)}'
                            : _fmt(_total),
                        style:
                            FunetTypography.labelSmall(color: muted).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (widget.showUnreadDot && !_listened) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                      const Spacer(),
                      PopupMenuButton<double>(
                        tooltip: 'Vitesse',
                        initialValue: _speed,
                        onSelected: (v) {
                          final wasPlaying = _playing;
                          final at = _progress;
                          _progressCtrl?.stop();
                          setState(() {
                            _speed = v;
                            _playing = false;
                            _progress = at;
                          });
                          if (wasPlaying) _togglePlay();
                        },
                        itemBuilder: (_) => [
                          for (final s in _speeds)
                            PopupMenuItem(value: s, child: Text('${s}×')),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Text(
                            '${_speed % 1 == 0 ? _speed.toInt() : _speed}×',
                            style: FunetTypography.labelSmall(color: accent)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (widget.transcript != null &&
            widget.transcript!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            widget.transcript!,
            softWrap: true,
            overflow: TextOverflow.clip,
            style: TextStyle(
              color: strong.withOpacity(0.88),
              fontSize: 13.5,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

/// Waveform FUNET — barres déterministes + progression animée.
class FunetWaveformPainter extends CustomPainter {
  FunetWaveformPainter({
    required this.progress,
    required this.playing,
    required this.seed,
    required this.activeColor,
    required this.idleColor,
  });

  final double progress;
  final bool playing;
  final int seed;
  final Color activeColor;
  final Color idleColor;

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 36;
    final gap = size.width / bars;
    final paintIdle = Paint()
      ..color = idleColor
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final paintActive = Paint()
      ..color = activeColor
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final pulse =
        playing ? (0.92 + 0.08 * math.sin(progress * math.pi * 8)) : 1.0;

    for (var i = 0; i < bars; i++) {
      final n = ((i * 47 + seed * 13) % 19) / 19.0;
      final h = (size.height * (0.28 + n * 0.72)) * pulse;
      final x = i * gap + gap / 2;
      final y1 = (size.height - h) / 2;
      final y2 = y1 + h;
      canvas.drawLine(
        Offset(x, y1),
        Offset(x, y2),
        (i / bars) <= progress ? paintActive : paintIdle,
      );
    }
  }

  @override
  bool shouldRepaint(covariant FunetWaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.playing != playing ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.idleColor != idleColor ||
        oldDelegate.seed != seed;
  }
}
