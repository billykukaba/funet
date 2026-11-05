import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_ai_preview_chip.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_scroll_autoplay.dart';
import 'package:funet/features/flow/presentation/widgets/funet_flow_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_long_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live.dart';
import 'package:funet/omni/agents/social/content_preview_client.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_ai_preview_sheet.dart';
import 'package:funet/features/sounds/funet_sound_catalog.dart';
import 'package:funet/features/sounds/funet_sound_chip.dart';
import 'package:funet/features/sounds/funet_sound_page.dart';

/// Short / long video — Pour toi (géométrie Flow immersive).
///
/// Un Short Live utilise la même géométrie / réactions Flow,
/// avec seulement le label SHORT LIVE.
/// Les vidéos longues ([FlowClip.isLongVideo]) ne démarrent jamais en autoplay.
class FlowShortClipView extends StatelessWidget {
  const FlowShortClipView({super.key, required this.clip});

  final FlowClip clip;

  @override
  Widget build(BuildContext context) {
    final target = FunetContentTarget.fromFlowClip(clip);
    final actions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
      shareLabel: '',
      viewsLabel: clip.viewsLabel ?? '0',
      includeViews: true,
    );
    final long = clip.isLongVideo;
    final sound = FunetSoundCatalog.forClip(clip);

    return FunetScrollAutoplay(
      videoId: 'flow-${clip.mediaUrl}',
      enabled: !long,
      showProgressBar: !long,
      child: ColoredBox(
        color: Colors.black,
        child: FunetFlowVideoPublication(
          reactions: actions,
          video: _FlowVideoSurface(
            mediaUrl: clip.mediaUrl,
            bottomMeta: _FlowReelMeta(clip: clip),
            trailingDisc: !long && sound != null,
            onSoundTap: sound == null || long
                ? null
                : () => FunetSoundPage.open(context, sound),
            liveBadge: clip.isShortLive
                ? const FunetShortLiveLabel(compact: false)
                : null,
            longVideoPlayback: long
                ? _FlowLongVideoGate(
                    videoId: 'flow-${clip.mediaUrl}',
                    duration: clip.duration ??
                        FunetHomeLongVideoGeometry.minLongHomeVideoDuration,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Live stream clip — géométrie Flow immersive (réactions superposées).
class FlowLiveClipView extends StatelessWidget {
  const FlowLiveClipView({super.key, required this.clip});

  final FlowClip clip;

  @override
  Widget build(BuildContext context) {
    final target = FunetContentTarget.fromFlowClip(clip);
    final actions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
    );

    return FunetScrollAutoplay(
      videoId: 'live-${clip.mediaUrl}',
      child: ColoredBox(
        color: Colors.black,
        child: FunetFlowVideoPublication(
          reactions: actions,
          video: _FlowVideoSurface(
            mediaUrl: clip.mediaUrl,
            liveBadge: _LiveBadge(durationMinutes: clip.liveDurationMinutes),
            bottomMeta: _FlowMeta(clip: clip),
          ),
        ),
      ),
    );
  }
}

/// Surface vidéo (overlays meta / live / lecture longue) — sans réactions.
class _FlowVideoSurface extends StatelessWidget {
  const _FlowVideoSurface({
    required this.mediaUrl,
    this.bottomMeta,
    this.liveBadge,
    this.trailingDisc = false,
    this.onSoundTap,
    this.longVideoPlayback,
  });

  final String mediaUrl;
  final Widget? bottomMeta;
  final Widget? liveBadge;
  final bool trailingDisc;
  final VoidCallback? onSoundTap;
  final Widget? longVideoPlayback;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metaRight = FunetFlowVideoGeometry.metaRightInsetFor(
          constraints.maxWidth,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              mediaUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Text(
                  'Vidéo',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 100,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Colors.transparent],
                  ),
                ),
              ),
            ),
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 200,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xB3000000),
                      Color(0x66000000),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            if (liveBadge != null)
              Positioned(
                top: 12,
                left: 12,
                child: liveBadge!,
              ),
            if (bottomMeta != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, metaRight, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: bottomMeta!),
                        if (trailingDisc && onSoundTap != null) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            key: const ValueKey('funet-flow-sound-disc'),
                            onTap: onSoundTap,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                mediaUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const ColoredBox(
                                    color: Colors.white30,
                                    child: Icon(
                                      Icons.music_note,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            // Au-dessus des meta pour les hits lecture/pause (hors zone réactions).
            if (longVideoPlayback != null) longVideoPlayback!,
          ],
        );
      },
    );
  }
}

/// Contrôle lecture/pause pour vidéos longues Flow — jamais d’autoplay.
class _FlowLongVideoGate extends StatefulWidget {
  const _FlowLongVideoGate({
    required this.videoId,
    required this.duration,
  });

  final String videoId;
  final Duration duration;

  @override
  State<_FlowLongVideoGate> createState() => _FlowLongVideoGateState();
}

class _FlowLongVideoGateState extends State<_FlowLongVideoGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  var _playing = false;

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _playing = false);
          _ticker.value = 0;
        }
      });
  }

  @override
  void dispose() {
    _ticker.dispose();
    FunetVideoAutoplayHub.instance.release(widget.videoId);
    super.dispose();
  }

  void _toggle() {
    if (_playing) {
      _ticker.stop();
      setState(() => _playing = false);
      FunetVideoAutoplayHub.instance.release(widget.videoId);
      return;
    }
    if (_ticker.value >= 1.0) _ticker.value = 0;
    _ticker.forward();
    setState(() => _playing = true);
    // Ne pas claim le hub : les longues ne participent pas à l’autoplay scroll.
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final metaRight = FunetFlowVideoGeometry.metaRightInsetFor(
          constraints.maxWidth,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            if (!_playing)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.28),
                  ),
                ),
              ),
            if (!_playing)
              Center(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const ValueKey('flow-long-play-center'),
                    customBorder: const CircleBorder(),
                    onTap: _toggle,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: reduce ? 36 : 40,
                          color: FunetColorRoles.reactionIcon,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (_playing)
              Positioned(
                left: 16,
                right: metaRight,
                bottom: 8,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _ticker,
                    builder: (context, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: _ticker.value,
                          minHeight: 3,
                          backgroundColor: const Color(0x66FFFFFF),
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
            // Contrôle à gauche, mi-hauteur — hors meta et hors réactions.
            Positioned(
              key: const ValueKey('flow-long-play-control'),
              left: 16,
              top: constraints.maxHeight * 0.42,
              child: Material(
                color: Colors.black.withValues(alpha: 0.4),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _toggle,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(
                      _playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FlowReelMeta extends StatefulWidget {
  const _FlowReelMeta({required this.clip});

  final FlowClip clip;

  @override
  State<_FlowReelMeta> createState() => _FlowReelMetaState();
}

class _FlowReelMetaState extends State<_FlowReelMeta> {
  bool _following = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    final username = _flowAuthorUsername(clip.author);
    final caption = clip.caption.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => ProfileNavigation.openUsername(context, username),
              child: FunetAvatar(
                imageUrl: clip.mediaUrl,
                size: 36,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => ProfileNavigation.openUsername(context, username),
                child: Text(
                  clip.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _following = !_following),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _following ? 'Suivi' : 'Suivre',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FunetAiPreviewChip(
          onTap: () => showFunetAiPreview(
            context,
            PublicationContentContext(
              publicationId: 'flow-${clip.mediaUrl.hashCode}',
              contentType: 'video',
              caption: clip.caption,
              authorName: clip.author,
              mediaUrl: clip.mediaUrl,
            ),
          ),
        ),
        if (caption.isNotEmpty) ...[
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const style = TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.3,
              );
              final painter = TextPainter(
                text: TextSpan(text: caption, style: style),
                maxLines: 2,
                textDirection: TextDirection.ltr,
              )..layout(maxWidth: constraints.maxWidth);
              final overflowing = painter.didExceedMaxLines;

              return GestureDetector(
                onTap: overflowing
                    ? () => setState(() => _expanded = !_expanded)
                    : null,
                child: RichText(
                  maxLines: _expanded ? null : 2,
                  overflow:
                      _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  text: TextSpan(
                    style: style,
                    children: [
                      TextSpan(text: caption),
                      if (overflowing && !_expanded)
                        TextSpan(
                          text: ' ...plus',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        if (FunetSoundCatalog.forClip(clip) case final sound?) ...[
          const SizedBox(height: 8),
          FunetSoundChip(sound: sound),
        ],
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({this.durationMinutes});

  final int? durationMinutes;

  @override
  Widget build(BuildContext context) {
    final duration = durationMinutes ?? FlowMockData.maxLiveDurationMinutes;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF3B30).withValues(alpha: 0.7),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.6,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${duration}m · max ${FlowMockData.maxLiveDurationMinutes}m',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowMeta extends StatefulWidget {
  const _FlowMeta({required this.clip});

  final FlowClip clip;

  @override
  State<_FlowMeta> createState() => _FlowMetaState();
}

class _FlowMetaState extends State<_FlowMeta> {
  bool _following = false;

  @override
  Widget build(BuildContext context) {
    final clip = widget.clip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => ProfileNavigation.openUsername(
                context,
                _flowAuthorUsername(clip.author),
              ),
              child: FunetAvatar(
                imageUrl: clip.mediaUrl,
                size: 36,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => ProfileNavigation.openUsername(
                  context,
                  _flowAuthorUsername(clip.author),
                ),
                child: Text(
                  clip.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FunetFollowButton(
              following: _following,
              compact: true,
              onPressed: () => setState(() => _following = !_following),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          clip.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
        if (FunetSoundCatalog.forClip(clip) case final sound?) ...[
          const SizedBox(height: 8),
          FunetSoundChip(sound: sound),
        ],
      ],
    );
  }
}

String _flowAuthorUsername(String handle) {
  const map = {
    '@AikoVibe': 'Aiko Vibe',
    '@LucaMotion': 'Luca Motion',
    '@MilaCraft': 'Mila Craft',
    '@NovaPulse': 'NovaPulse',
    '@SkyRift': 'SkyRift',
    '@OceanRae': 'OceanRae',
    '@StudioDepth': 'Studio Depth',
  };
  return map[handle] ?? handle.replaceFirst('@', '');
}
