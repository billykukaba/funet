import 'package:flutter/material.dart';
import 'package:funet/core/interactions/home_publication_pulse_bus.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';
import 'package:funet/core/video/flow_deep_link_store.dart';
import 'package:funet/core/video/funet_active_video_controller.dart';
import 'package:funet/core/video/funet_video_focus_binder.dart';
import 'package:funet/core/widgets/funet_double_tap_burst.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';
import 'package:funet/features/publish/photo_video/funet_photo_video_player.dart';
import 'package:funet/features/publish/photo_video/photo_video_store.dart';

/// Surface vidéo Home unifiée — focus, autoplay, contrôles, réactions bas.
class FunetHomeVideoSurface extends StatelessWidget {
  const FunetHomeVideoSurface({
    super.key,
    required this.videoId,
    required this.mediaUrl,
    required this.reactions,
    this.aspectRatio = 16 / 9,
    this.borderRadius,
    this.openInFlowClipId,
    this.badge,
    this.duration = const Duration(seconds: 28),
    this.fit = BoxFit.cover,
    this.publication,
    this.photoVideoProjectId,
  });

  final String videoId;
  final String mediaUrl;
  final List<ReactionAction> reactions;
  final double aspectRatio;
  final BorderRadius? borderRadius;
  final String? openInFlowClipId;
  final Widget? badge;
  final Duration duration;
  final BoxFit fit;
  final FunetPublicationContext? publication;
  /// Si défini, lecture animée photo→vidéo (vraie séquence, pas image fixe).
  final String? photoVideoProjectId;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(FunetRadius.image);
    return FunetVideoFocusBinder(
      videoId: videoId,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boundedH = constraints.maxHeight.isFinite &&
              constraints.maxHeight < double.infinity &&
              constraints.maxHeight > 0;
          final surface = ClipRRect(
            borderRadius: radius,
            child: ListenableBuilder(
              listenable: FunetActiveVideoController.instance,
              builder: (context, _) {
                final ctrl = FunetActiveVideoController.instance;
                final active = ctrl.isActive(videoId);
                if (active) ctrl.setDuration(duration);

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (photoVideoProjectId != null)
                      _HomePhotoVideoLayer(
                        projectId: photoVideoProjectId!,
                        videoId: videoId,
                        fit: fit,
                        fallbackUrl: mediaUrl,
                      )
                    else
                      Image.network(
                        mediaUrl,
                        fit: fit,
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
                    if (active && ctrl.playing)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                FunetColorRoles.jarvisListening
                                    .withOpacity(0.05),
                                Colors.transparent,
                                Colors.black.withOpacity(0.35),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x33000000),
                              Color(0x00000000),
                              Color(0x99000000),
                            ],
                          ),
                        ),
                      ),
                    if (badge != null)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: badge!,
                      ),
                    Positioned.fill(
                      child: _HomeVideoTapLayer(
                        videoId: videoId,
                        active: active,
                        playing: active && ctrl.playing,
                        openInFlowClipId: openInFlowClipId,
                        likeId: _firstContentId(reactions, ReactionKind.like),
                        favoriteId:
                            _firstContentId(reactions, ReactionKind.favorite),
                        onTogglePlay: () {
                          if (openInFlowClipId != null) {
                            FlowDeepLinkStore.instance
                                .openClip(openInFlowClipId!);
                            return;
                          }
                          if (!active) {
                            ctrl.reportVisibility(videoId, 1);
                            ctrl.play();
                            return;
                          }
                          ctrl.togglePlayPause();
                        },
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: AnimatedOpacity(
                        duration: FunetMotion.duration(
                          context,
                          FunetMotion.standard,
                        ),
                        curve: FunetMotion.enterCurve,
                        opacity: active ? 1 : 0,
                        child: IgnorePointer(
                          ignoring: !active,
                          child: _ActiveVideoChrome(
                            controller: ctrl,
                            reactions: reactions,
                          ),
                        ),
                      ),
                    ),
                    // Présence JARVIS — toujours accessible, bas droite.
                    if (publication != null)
                      Positioned(
                        right: 8,
                        bottom: active ? 78 : 10,
                        child: JarvisPublicationButton(
                          publication: publication!,
                          size: 24,
                        ),
                      ),
                  ],
                );
              },
            ),
          );

          if (boundedH) {
            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: surface,
            );
          }
          return AspectRatio(aspectRatio: aspectRatio, child: surface);
        },
      ),
    );
  }
}

class _ActiveVideoChrome extends StatelessWidget {
  const _ActiveVideoChrome({
    required this.controller,
    required this.reactions,
  });

  final FunetActiveVideoController controller;
  final List<ReactionAction> reactions;

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = controller.duration;
    final pos = Duration(
      milliseconds: (controller.progress * total.inMilliseconds).round(),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x00000000),
            Color(0xCC000000),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 28, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                FunetPressablePlay(
                  playing: controller.playing,
                  onTap: controller.togglePlayPause,
                ),
                const SizedBox(width: 6),
                Text(
                  _fmt(pos),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 2.5,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                      activeTrackColor: FunetColorRoles.jarvisListening,
                      inactiveTrackColor: Colors.white.withOpacity(0.22),
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: controller.progress.clamp(0.0, 1.0),
                      onChanged: controller.seek,
                    ),
                  ),
                ),
                Text(
                  _fmt(total),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (reactions.isNotEmpty) ...[
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: HomeReactionCluster(
                    actions: reactions,
                    axis: Axis.horizontal,
                    buttonSize: FunetReactionChrome.videoButtonSize,
                    spacing: FunetReactionChrome.videoSpacing,
                    showCounts: true,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FunetPressablePlay extends StatelessWidget {
  const FunetPressablePlay({
    super.key,
    required this.playing,
    required this.onTap,
  });

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onTap,
      scale: FunetMotion.microPressScale,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: AnimatedSwitcher(
            duration: FunetMotion.duration(context, FunetMotion.fast),
            child: FunetIcon(
              key: ValueKey(playing),
              playing ? FunetSymbols.pause : FunetSymbols.playArrow,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

String? _firstContentId(List<ReactionAction> reactions, ReactionKind kind) {
  for (final a in reactions) {
    if (a.kind == kind && a.contentId != null) return a.contentId;
  }
  return null;
}

/// Tap play/pause + double-tap like/favorite (Module 6).
class _HomeVideoTapLayer extends StatefulWidget {
  const _HomeVideoTapLayer({
    required this.videoId,
    required this.active,
    required this.playing,
    required this.onTogglePlay,
    this.openInFlowClipId,
    this.likeId,
    this.favoriteId,
  });

  final String videoId;
  final bool active;
  final bool playing;
  final VoidCallback onTogglePlay;
  final String? openInFlowClipId;
  final String? likeId;
  final String? favoriteId;

  @override
  State<_HomeVideoTapLayer> createState() => _HomeVideoTapLayerState();
}

class _HomeVideoTapLayerState extends State<_HomeVideoTapLayer> {
  bool _flash = false;
  bool _burst = false;
  int _burstKey = 0;
  FunetCelebrationSignature _burstKind = FunetCelebrationSignature.like;

  void _onTap() {
    widget.onTogglePlay();
    if (FunetMotion.reduce(context)) return;
    setState(() => _flash = true);
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _flash = false);
    });
  }

  void _onDoubleTap() {
    if (widget.openInFlowClipId != null) {
      FlowDeepLinkStore.instance.openClip(widget.openInFlowClipId!);
      return;
    }
    if (widget.favoriteId != null) {
      HomePublicationPulseBus.pulseFavorite(widget.favoriteId!);
      _showBurst(FunetCelebrationSignature.favorite);
      return;
    }
    if (widget.likeId != null) {
      HomePublicationPulseBus.pulseLike(widget.likeId!);
      _showBurst(FunetCelebrationSignature.like);
    }
  }

  void _showBurst(FunetCelebrationSignature kind) {
    if (FunetMotion.reduce(context)) return;
    setState(() {
      _burstKind = kind;
      _burstKey++;
      _burst = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showIdleIcon = !widget.active || !widget.playing;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      onDoubleTap: _onDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AnimatedOpacity(
              duration: FunetMotion.duration(context, FunetMotion.fast),
              opacity: (showIdleIcon || _flash) ? 1.0 : 0.0,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.42),
                  shape: BoxShape.circle,
                ),
                child: FunetIcon(
                  widget.playing
                      ? FunetSymbols.pause
                      : (widget.active
                          ? FunetSymbols.playArrow
                          : FunetSymbols.playCircle),
                  color: Colors.white.withOpacity(0.95),
                  size: 34,
                ),
              ),
            ),
          ),
          if (_burst)
            Center(
              child: FunetDoubleTapBurst(
                key: ValueKey(_burstKey),
                kind: _burstKind,
                onCompleted: () {
                  if (mounted) setState(() => _burst = false);
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Couche photo→vidéo synchronisée avec le focus Home (autoplay / pause).
class _HomePhotoVideoLayer extends StatefulWidget {
  const _HomePhotoVideoLayer({
    required this.projectId,
    required this.videoId,
    required this.fit,
    required this.fallbackUrl,
  });

  final String projectId;
  final String videoId;
  final BoxFit fit;
  final String fallbackUrl;

  @override
  State<_HomePhotoVideoLayer> createState() => _HomePhotoVideoLayerState();
}

class _HomePhotoVideoLayerState extends State<_HomePhotoVideoLayer> {
  final _playerKey = GlobalKey<FunetPhotoVideoPlayerState>();
  bool? _lastShouldPlay;

  @override
  Widget build(BuildContext context) {
    final project = PhotoVideoStore.instance.byId(widget.projectId);
    if (project == null || project.slides.isEmpty) {
      return Image.network(widget.fallbackUrl, fit: widget.fit);
    }

    return ListenableBuilder(
      listenable: FunetActiveVideoController.instance,
      builder: (context, _) {
        final ctrl = FunetActiveVideoController.instance;
        final shouldPlay =
            ctrl.isActive(widget.videoId) && ctrl.playing;
        if (_lastShouldPlay != shouldPlay) {
          _lastShouldPlay = shouldPlay;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final player = _playerKey.currentState;
            if (player == null || !mounted) return;
            if (shouldPlay) {
              player.play();
            } else {
              player.pause();
            }
          });
        }
        return FunetPhotoVideoPlayer(
          key: _playerKey,
          project: project,
          autoplay: false,
          showControls: false,
          fit: widget.fit,
        );
      },
    );
  }
}
