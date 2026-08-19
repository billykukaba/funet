import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/video/funet_home_video_surface.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_live_pulse_dot.dart';
import 'package:funet/features/home/presentation/widgets/home_live_reco_card.dart';
import 'package:funet/features/home/presentation/widgets/home_short_live_dims.dart';

export 'package:funet/features/home/presentation/widgets/home_short_live_dims.dart';

/// Carte Short Live Home — format vertical, famille visuelle Live, autoplay silencieux.
class HomeShortLiveCard extends StatelessWidget {
  const HomeShortLiveCard({super.key, required this.clip});

  final FlowClip clip;

  static String _formatDuration(Duration d) {
    final total = d.inSeconds.clamp(0, 59 * 60);
    final m = total ~/ 60;
    final s = total % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final width = HomeShortLiveDims.cardWidth(context);
    final height = HomeShortLiveDims.railHeight(context);
    final radius = BorderRadius.circular(HomeShortLiveDims.radius(context));
    final target = FunetContentTarget.fromFlowClip(clip);
    final pub = FunetPublicationContext.fromFlowClip(clip);
    final reactions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
      shareLabel: '',
      includeViews: false,
    );
    final duration = Duration(
      seconds: clip.durationSeconds ??
          ((clip.liveDurationMinutes ?? 1) * 20).clamp(15, 59),
    );

    return Semantics(
      button: true,
      label:
          'Short Live, ${clip.author}, ${clip.caption}, ${_formatDuration(duration)}',
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: Colors.white.withOpacity(0.08)),
            boxShadow: [
              ...FunetShadows.floating,
              BoxShadow(
                color: FunetColorRoles.liveState.withOpacity(0.14),
                blurRadius: 20,
                spreadRadius: -5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FunetHomeVideoSurface(
                  videoId: 'home-shortlive-${clip.id}',
                  mediaUrl: clip.mediaUrl,
                  reactions: reactions,
                  aspectRatio: width / height,
                  borderRadius: BorderRadius.zero,
                  openInFlowClipId: clip.id,
                  duration: duration,
                  publication: pub,
                  photoVideoProjectId: clip.photoVideoProjectId,
                  badge: const _ShortLiveBadge(),
                ),
                Positioned(
                  top: 12,
                  right: 10,
                  child: _DurationChip(label: _formatDuration(duration)),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 86,
                  child: IgnorePointer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            FunetAvatar(
                              imageUrl:
                                  'https://i.pravatar.cc/150?u=${clip.author.hashCode}',
                              size: 30,
                              borderWidth: 1.3,
                              borderColor: Colors.white.withOpacity(0.85),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                clip.author,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FunetTypography.labelMedium(
                                  color: Colors.white,
                                ).copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            if (clip.viewsLabel != null &&
                                clip.viewsLabel!.isNotEmpty)
                              Text(
                                clip.viewsLabel!,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          clip.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.22,
                          ),
                        ),
                        if (clip.sourceLiveTitle != null &&
                            clip.sourceLiveTitle!.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Depuis · ${clip.sourceLiveTitle}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.55),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Badge SHORT LIVE — famille Live Recommender, identité distincte.
class _ShortLiveBadge extends StatelessWidget {
  const _ShortLiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 5, 9, 5),
      decoration: BoxDecoration(
        color: const Color(0xE61A0F14),
        borderRadius: BorderRadius.circular(FunetRadius.xs),
        border: Border.all(
          color: FunetColorRoles.liveState.withOpacity(0.85),
        ),
        boxShadow: [
          BoxShadow(
            color: FunetColorRoles.liveState.withOpacity(0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetLivePulseDot(
            size: 5.5,
            color: FunetColorRoles.liveState,
            showHalo: true,
          ),
          SizedBox(width: 6),
          Text(
            'SHORT LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(FunetRadius.xs),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Carte vidéo Home immersive générique (Flow Video / Photo Video).
class HomeImmersiveFlowCard extends StatelessWidget {
  const HomeImmersiveFlowCard({
    super.key,
    required this.clip,
    required this.kind,
  });

  final FlowClip clip;
  final FunetPublicationKind kind;

  @override
  Widget build(BuildContext context) {
    final width = HomeLiveRecoDims.cardWidth(context);
    final height = HomeLiveRecoDims.railHeight(context);
    final radius = BorderRadius.circular(HomeLiveRecoDims.radius(context));
    final target = FunetContentTarget.fromFlowClip(clip);
    final pub = FunetPublicationContext.fromFlowClip(clip);
    final reactions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
      shareLabel: '',
      includeViews: false,
    );

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: FunetShadows.floating,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: FunetHomeVideoSurface(
                  videoId: 'home-flow-${clip.id}',
                  mediaUrl: clip.mediaUrl,
                  reactions: reactions,
                  aspectRatio: width / height,
                  borderRadius: BorderRadius.zero,
                  openInFlowClipId: clip.id,
                  duration: Duration(seconds: clip.durationSeconds ?? 24),
                  publication: pub,
                  photoVideoProjectId: clip.photoVideoProjectId,
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 86,
                child: IgnorePointer(
                  child: Row(
                    children: [
                      FunetAvatar(
                        imageUrl:
                            'https://i.pravatar.cc/150?u=${clip.author.hashCode}',
                        size: 28,
                        borderWidth: 1.2,
                        borderColor: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          clip.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FunetTypography.labelMedium(
                            color: Colors.white,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vidéo Flow recommandée dans Home — hors Short Live.
class HomeFlowVideoCard extends StatelessWidget {
  const HomeFlowVideoCard({super.key, required this.clip});

  final FlowClip clip;

  @override
  Widget build(BuildContext context) {
    return HomeImmersiveFlowCard(
      clip: clip,
      kind: clip.isPhotoVideo
          ? FunetPublicationKind.photoVideo
          : FunetPublicationKind.flowVideo,
    );
  }
}
