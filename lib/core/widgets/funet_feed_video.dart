import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/video/funet_feed_video_coordinator.dart';
import 'package:funet/core/video/funet_video_urls.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Lecteur vidéo de feed FUNET (Home / Flow shorts / Découvrir).
///
/// - Autoplay si suffisamment visible (ou via [forceActive])
/// - Une seule vidéo active (coordinator)
/// - Tap = pause/reprise · Double-tap = [onDoubleTapAuthor]
/// - Contrôles + seek discrets, auto-masqués
///
/// Ne pas utiliser pour les LIVE Flow.
class FunetFeedVideo extends StatefulWidget {
  const FunetFeedVideo({
    super.key,
    required this.id,
    required this.url,
    this.aspectRatio = 16 / 9,
    this.expand = false,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.onDoubleTapAuthor,
    this.forceActive,
    this.visibilityThreshold = 0.55,
    this.looping = true,
    this.showCenterPlayHint = true,
    this.refinedChrome = false,
  });

  final String id;
  final String url;

  /// Ratio du cadre. Ignoré si [expand] est true.
  final double aspectRatio;

  /// Remplit le parent (Flow PageView) au lieu d’un [AspectRatio].
  final bool expand;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onDoubleTapAuthor;

  /// Si non-null (ex. PageView Flow) : true = play, false = pause.
  final bool? forceActive;

  final double visibilityThreshold;
  final bool looping;
  final bool showCenterPlayHint;

  /// Finition overlays Home long video — n’altère pas la logique du lecteur.
  /// Désactivé par défaut pour Short Live / Flow / rails.
  final bool refinedChrome;

  @override
  State<FunetFeedVideo> createState() => _FunetFeedVideoState();
}

class _FunetFeedVideoState extends State<FunetFeedVideo> {
  VideoPlayerController? _controller;
  var _initialized = false;
  var _initFailed = false;
  var _initializing = false;
  var _userPaused = false;
  var _controlsVisible = false;
  var _visibleEnough = false;
  Duration? _lastUiPos;
  Timer? _hideControlsTimer;
  Timer? _tapTimer;
  var _tapCount = 0;

  FunetFeedVideoCoordinator get _coord => FunetFeedVideoCoordinator.instance;

  @override
  void initState() {
    super.initState();
    _coord.register(widget.id, _pauseFromCoordinator);
    if (widget.forceActive == true) {
      _initController();
    }
  }

  @override
  void didUpdateWidget(covariant FunetFeedVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _coord.unregister(oldWidget.id);
      _coord.register(widget.id, _pauseFromCoordinator);
    }
    if (oldWidget.url != widget.url) {
      _disposeController();
      if (widget.forceActive == true || _visibleEnough) {
        _initController();
      }
    } else if (oldWidget.forceActive != widget.forceActive) {
      if (widget.forceActive == true && _controller == null) {
        _initController();
      } else {
        _syncPlayback();
      }
    }
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _tapTimer?.cancel();
    _coord.unregister(widget.id);
    _disposeController();
    super.dispose();
  }

  Future<void> _initController() async {
    if (_initializing || _controller != null) return;
    _initializing = true;
    final resolved = FunetVideoUrls.resolve(widget.url, seed: widget.id);
    final controller = VideoPlayerController.networkUrl(Uri.parse(resolved));
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || _controller != controller) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(widget.looping);
      controller.addListener(_onTick);
      setState(() {
        _initialized = true;
        _initFailed = false;
        _initializing = false;
      });
      _syncPlayback();
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      if (_controller == controller) _controller = null;
      setState(() {
        _initialized = false;
        _initFailed = true;
        _initializing = false;
      });
    }
  }

  void _disposeController() {
    final c = _controller;
    _controller = null;
    _initialized = false;
    _initializing = false;
    c?.removeListener(_onTick);
    c?.dispose();
  }

  void _onTick() {
    if (!mounted) return;
    final pos = _controller?.value.position;
    if (!_controlsVisible &&
        pos != null &&
        _lastUiPos != null &&
        (pos - _lastUiPos!).inMilliseconds.abs() < 200) {
      return;
    }
    _lastUiPos = pos;
    setState(() {});
  }

  void _pauseFromCoordinator() {
    final c = _controller;
    if (c != null && c.value.isInitialized && c.value.isPlaying) {
      c.pause();
    }
    if (mounted) setState(() {});
  }

  bool get _shouldAutoplay {
    if (_userPaused) return false;
    if (widget.forceActive != null) return widget.forceActive!;
    return _visibleEnough;
  }

  void _syncPlayback() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    if (_shouldAutoplay) {
      _coord.claim(widget.id);
      if (!c.value.isPlaying) {
        c.play();
      }
    } else {
      if (c.value.isPlaying) {
        c.pause();
      }
      if (_coord.activeId == widget.id) {
        _coord.release(widget.id);
      }
    }
    if (mounted) setState(() {});
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final enough = info.visibleFraction >= widget.visibilityThreshold;
    if (enough && _controller == null && !_initFailed && !_initializing) {
      _initController();
    }
    if (enough == _visibleEnough) return;
    _visibleEnough = enough;
    if (!enough) {
      // Sortie de zone → reset pause manuelle pour reprise auto au retour.
      _userPaused = false;
    }
    _syncPlayback();
  }

  void _togglePlayPause() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    if (c.value.isPlaying) {
      _userPaused = true;
      c.pause();
      _coord.release(widget.id);
    } else {
      _userPaused = false;
      _coord.claim(widget.id);
      c.play();
    }
    _revealControls();
    setState(() {});
  }

  void _handleTap() {
    _tapCount++;
    if (_tapCount == 1) {
      _tapTimer?.cancel();
      _tapTimer = Timer(const Duration(milliseconds: 280), () {
        if (_tapCount == 1) {
          _togglePlayPause();
        }
        _tapCount = 0;
      });
    } else {
      _tapTimer?.cancel();
      _tapCount = 0;
      widget.onDoubleTapAuthor?.call();
      _revealControls();
    }
  }

  void _revealControls() {
    setState(() => _controlsVisible = true);
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _controlsVisible = false);
    });
  }

  Future<void> _seekRelative(Duration delta) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    final total = c.value.duration;
    var next = c.value.position + delta;
    if (next < Duration.zero) next = Duration.zero;
    if (total > Duration.zero && next > total) next = total;
    await c.seekTo(next);
    _revealControls();
    setState(() {});
  }

  Future<void> _seekFraction(double fraction) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    final total = c.value.duration;
    if (total <= Duration.zero) return;
    final ms = (total.inMilliseconds * fraction.clamp(0.0, 1.0)).round();
    await c.seekTo(Duration(milliseconds: ms));
    _revealControls();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.zero;
    final child = VisibilityDetector(
      key: Key('funet-feed-video-${widget.id}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: ClipRRect(
          borderRadius: radius,
          child: ColoredBox(
            color: Colors.black,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildVideoSurface(),
                if (_controlsVisible) _buildControlsScrim(),
                if (_controlsVisible) _buildControls(),
                // Progression toujours manipulable (discrète si contrôles masqués).
                _buildSeekBar(expanded: _controlsVisible),
                if (_showPausedHint) _buildPausedHint(),
              ],
            ),
          ),
        ),
      ),
    );

    return widget.expand
        ? child
        : AspectRatio(aspectRatio: widget.aspectRatio, child: child);
  }

  bool get _showPausedHint {
    if (!widget.showCenterPlayHint) return false;
    final c = _controller;
    if (c == null || !c.value.isInitialized) return false;
    return _userPaused || !c.value.isPlaying;
  }

  Widget _buildVideoSurface() {
    final c = _controller;
    if (_initFailed) {
      return Center(
        child: FunetIcon(
          FunetSymbols.playCircle,
          size: 40,
          color: Colors.white.withOpacity(0.55),
        ),
      );
    }
    if (!_initialized || c == null) {
      return const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return FittedBox(
      fit: widget.fit,
      child: SizedBox(
        width: c.value.size.width,
        height: c.value.size.height,
        child: VideoPlayer(c),
      ),
    );
  }

  Widget _buildPausedHint() {
    return IgnorePointer(
      child: Center(
        child: AnimatedOpacity(
          opacity: _controlsVisible ? 0.0 : 0.72,
          duration: FunetMotion.duration(context, FunetMotion.fast),
          curve: FunetMotion.curve(context, FunetMotion.softSnap),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(
                widget.refinedChrome ? 0.22 : 0.28,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(
                  widget.refinedChrome ? 0.14 : 0.18,
                ),
                width: widget.refinedChrome ? 0.55 : 1,
              ),
            ),
            child: FunetIcon(
              FunetSymbols.playCircle,
              size: 30,
              color: Colors.white.withOpacity(0.92),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlsScrim() {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: 1,
        duration: FunetMotion.duration(context, FunetMotion.fast),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(widget.refinedChrome ? 0.06 : 0.08),
                Colors.transparent,
                Colors.black.withOpacity(widget.refinedChrome ? 0.34 : 0.42),
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSeekBar({required bool expanded}) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    final total = c.value.duration;
    final pos = c.value.position;
    final fraction = total.inMilliseconds <= 0
        ? 0.0
        : (pos.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          expanded ? 10 : 0,
          0,
          expanded ? 10 : 0,
          expanded ? 4 : 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (expanded)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Text(
                      _format(pos),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.88),
                        shadows: const [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _format(total),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.88),
                        shadows: const [
                          Shadow(blurRadius: 4, color: Colors.black54),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: expanded ? 2.5 : 1.5,
                thumbShape: RoundSliderThumbShape(
                  enabledThumbRadius: expanded ? 5.5 : 0.1,
                ),
                overlayShape: RoundSliderOverlayShape(
                  overlayRadius: expanded ? 11 : 7,
                ),
                activeTrackColor: FunetColorRoles.activeIndicator
                    .withOpacity(expanded ? 0.95 : 0.75),
                inactiveTrackColor: Colors.white.withOpacity(
                  expanded
                      ? (widget.refinedChrome ? 0.20 : 0.22)
                      : (widget.refinedChrome ? 0.12 : 0.14),
                ),
                thumbColor: Colors.white,
                overlayColor:
                    FunetColorRoles.activeIndicator.withOpacity(0.18),
              ),
              child: Slider(
                value: fraction,
                onChanged: (v) {
                  _seekFraction(v);
                  if (!expanded) _revealControls();
                },
                onChangeStart: (_) => _revealControls(),
                onChangeEnd: (_) => _revealControls(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    final c = _controller;
    final playing = c != null && c.value.isInitialized && c.value.isPlaying;

    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 48),
        child: Column(
          children: [
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ControlIconButton(
                  icon: Icons.replay_10_rounded,
                  semanticLabel: 'Reculer de 10 secondes',
                  refined: widget.refinedChrome,
                  onTap: () => _seekRelative(const Duration(seconds: -10)),
                ),
                const SizedBox(width: 16),
                _ControlIconButton(
                  icon: playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  large: true,
                  refined: widget.refinedChrome,
                  semanticLabel: playing ? 'Pause' : 'Lecture',
                  onTap: _togglePlayPause,
                ),
                const SizedBox(width: 16),
                _ControlIconButton(
                  icon: Icons.forward_10_rounded,
                  semanticLabel: 'Avancer de 10 secondes',
                  refined: widget.refinedChrome,
                  onTap: () => _seekRelative(const Duration(seconds: 10)),
                ),
              ],
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    if (h > 0) return '$h:$m:$s';
    return '${d.inMinutes}:$s';
  }
}

class _ControlIconButton extends StatelessWidget {
  const _ControlIconButton({
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.large = false,
    this.refined = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final bool large;
  final bool refined;

  @override
  Widget build(BuildContext context) {
    final size = large ? 48.0 : 38.0;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.black.withOpacity(refined ? 0.24 : 0.28),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(refined ? 0.14 : 0.16),
                width: refined ? 0.55 : 1,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white.withOpacity(0.95),
              size: large ? 26 : 20,
            ),
          ),
        ),
      ),
    );
  }
}
