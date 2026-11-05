import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_scroll_autoplay.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';

/// Lecteur vidéo FUNET (mock controllable) : pause, seek, durée.
///
/// Ne pas utiliser dans Flow — les clips Flow gardent leur UX dédiée.
class FunetControllableVideo extends StatefulWidget {
  const FunetControllableVideo({
    super.key,
    required this.videoId,
    required this.child,
    this.duration = const Duration(seconds: 12),
    this.showDuration = true,
    this.scrollAutoplay = false,
    this.compact = false,
    this.playbackMode = FunetVideoPlaybackMode.fullAutoplay,
    this.onOpenFullscreen,
    this.isActive = true,
  });

  final String videoId;
  final Widget child;

  /// Durée totale affichée / scrubbable.
  final Duration duration;

  /// Affiche la durée (toujours vrai hors Flow).
  final bool showDuration;

  /// Se synchronise avec [FunetVideoAutoplayHub] (Home feed).
  final bool scrollAutoplay;

  /// Barre plus discrète (cartes feed).
  final bool compact;

  /// Mode de lecture (preview Short Live vs autoplay vs plein écran).
  final FunetVideoPlaybackMode playbackMode;

  /// Si fourni (ex. Home feed) : tap ouvre le plein écran au lieu de play/pause.
  final VoidCallback? onOpenFullscreen;

  /// Si `false`, pause et pas d’auto-start (économie de ressources).
  /// Short Live Home / plein écran : seule la page ou carte active lit.
  final bool isActive;

  @override
  State<FunetControllableVideo> createState() => _FunetControllableVideoState();
}

class _FunetControllableVideoState extends State<FunetControllableVideo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  var _playing = false;
  var _dragging = false;
  var _controlsVisible = true;

  Duration get _total =>
      widget.duration.inMilliseconds <= 0
          ? const Duration(seconds: 12)
          : widget.duration;

  Duration get _position {
    final ms = (_ticker.value * _total.inMilliseconds).round();
    return Duration(milliseconds: ms.clamp(0, _total.inMilliseconds));
  }

  bool get _isPreview =>
      widget.playbackMode == FunetVideoPlaybackMode.shortLivePreview;

  bool get _isFullscreenFull =>
      widget.playbackMode == FunetVideoPlaybackMode.fullscreenFullPlayback;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: _total)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          if (_isPreview && _playing) {
            // Extrait en boucle — jamais la Live complète.
            _ticker
              ..value = 0
              ..forward();
            return;
          }
          setState(() => _playing = false);
          _ticker.value = 0;
        }
      });
    if (widget.scrollAutoplay && !_isPreview) {
      FunetVideoAutoplayHub.instance.addListener(_onHub);
    }
    // Preview Short Live / plein écran : lecture seulement si actif.
    if (widget.isActive && (_isPreview || _isFullscreenFull)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isActive) _play();
      });
    }
  }

  @override
  void didUpdateWidget(covariant FunetControllableVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      final progress = _ticker.value;
      _ticker.duration = _total;
      _ticker.value = progress;
    }
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive && (_isPreview || _isFullscreenFull)) {
        _play();
      } else if (!widget.isActive && _playing) {
        _pause();
      }
    }
  }

  @override
  void dispose() {
    if (widget.scrollAutoplay && !_isPreview) {
      FunetVideoAutoplayHub.instance.removeListener(_onHub);
    }
    _ticker.dispose();
    super.dispose();
  }

  void _onHub() {
    if (!widget.scrollAutoplay || _isPreview || !mounted) return;
    final active =
        FunetVideoAutoplayHub.instance.activeId == widget.videoId;
    if (active && !_playing && !_dragging) {
      _play();
    } else if (!active && _playing) {
      _pause();
    }
  }

  void _play() {
    if (_ticker.value >= 1.0) _ticker.value = 0;
    _ticker.forward();
    setState(() {
      _playing = true;
      _controlsVisible = true;
    });
  }

  void _pause() {
    _ticker.stop();
    setState(() => _playing = false);
  }

  void _togglePlay() {
    if (_playing) {
      _pause();
    } else {
      _play();
    }
  }

  void _seekRelative(Duration delta) {
    final next = _position + delta;
    final clamped = next.inMilliseconds.clamp(0, _total.inMilliseconds);
    final value = clamped / _total.inMilliseconds;
    _ticker.value = value;
    if (_playing) {
      _ticker.forward();
    }
    setState(() => _controlsVisible = true);
  }

  void _seekFraction(double value) {
    _ticker.value = value.clamp(0.0, 1.0);
    setState(() {});
  }

  String _format(Duration d) {
    final totalSec = d.inSeconds;
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final shell = AnimatedBuilder(
      animation: _ticker,
      builder: (context, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: () =>
                        _seekRelative(const Duration(seconds: -10)),
                    onTap: widget.onOpenFullscreen ?? _togglePlay,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: () =>
                        _seekRelative(const Duration(seconds: 10)),
                    onTap: widget.onOpenFullscreen ?? _togglePlay,
                  ),
                ),
              ],
            ),
            if (!_playing && !_isPreview)
              IgnorePointer(
                child: Center(
                  child: Container(
                    width: widget.compact ? 48 : 56,
                    height: widget.compact ? 48 : 56,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: widget.compact ? 30 : 36,
                    ),
                  ),
                ),
              ),
            // Preview Short Live : pas de barre de contrôles complète.
            if (!_isPreview &&
                (_controlsVisible || _playing || _dragging))
              Positioned(
                left: 8,
                right: 8,
                bottom: widget.compact ? 6 : 10,
                child: _ControlBar(
                  position: _position,
                  total: _total,
                  playing: _playing,
                  showDuration: widget.showDuration,
                  compact: widget.compact,
                  format: _format,
                  onToggle: _togglePlay,
                  onSeekStart: () {
                    _dragging = true;
                    _ticker.stop();
                  },
                  onSeek: _seekFraction,
                  onSeekEnd: (v) {
                    _dragging = false;
                    _seekFraction(v);
                    if (_playing) _ticker.forward();
                    setState(() {});
                  },
                ),
              ),
            if (!_isPreview &&
                widget.showDuration &&
                !_playing &&
                !_dragging &&
                !_controlsVisible)
              Positioned(
                bottom: widget.compact ? 8 : 12,
                right: 10,
                child: _DurationChip(label: _format(_total)),
              ),
          ],
        );
      },
    );

    // Preview Short Live : jamais branché sur le hub autoplay Home.
    if (_isPreview || !widget.scrollAutoplay) return shell;

    return FunetScrollAutoplay(
      videoId: widget.videoId,
      enabled: true,
      showProgressBar: false,
      child: shell,
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ControlBar extends StatelessWidget {
  const _ControlBar({
    required this.position,
    required this.total,
    required this.playing,
    required this.showDuration,
    required this.compact,
    required this.format,
    required this.onToggle,
    required this.onSeekStart,
    required this.onSeek,
    required this.onSeekEnd,
  });

  final Duration position;
  final Duration total;
  final bool playing;
  final bool showDuration;
  final bool compact;
  final String Function(Duration) format;
  final VoidCallback onToggle;
  final VoidCallback onSeekStart;
  final ValueChanged<double> onSeek;
  final ValueChanged<double> onSeekEnd;

  @override
  Widget build(BuildContext context) {
    final value = total.inMilliseconds == 0
        ? 0.0
        : position.inMilliseconds / total.inMilliseconds;

    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 6,
          vertical: compact ? 2 : 4,
        ),
        child: Row(
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: onToggle,
              icon: Icon(
                playing ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 22,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2.5,
                  thumbShape: RoundSliderThumbShape(
                    enabledThumbRadius: compact ? 5 : 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                  activeTrackColor: Colors.white,
                  inactiveTrackColor: Colors.white38,
                  thumbColor: Colors.white,
                ),
                child: Slider(
                  value: value.clamp(0.0, 1.0),
                  onChangeStart: (_) => onSeekStart(),
                  onChanged: onSeek,
                  onChangeEnd: onSeekEnd,
                ),
              ),
            ),
            if (showDuration)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  '${format(position)} / ${format(total)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 10 : 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Parse `m:ss` / `mm:ss` → [Duration], sinon null.
Duration? funetParseDurationLabel(String? label) {
  if (label == null || label.isEmpty) return null;
  final parts = label.trim().split(':');
  if (parts.length != 2) return null;
  final m = int.tryParse(parts[0]);
  final s = int.tryParse(parts[1]);
  if (m == null || s == null) return null;
  return Duration(minutes: m, seconds: s);
}

/// Durée déterministe à partir d’un id (mocks sans label).
Duration funetSeededDuration(String id, {int minSeconds = 20, int span = 280}) {
  final total = minSeconds + (id.hashCode.abs() % span);
  return Duration(seconds: total);
}
