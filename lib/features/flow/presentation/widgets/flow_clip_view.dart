import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/widgets/publication_type_label.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/features/flow/presentation/widgets/flow_live_reaction_bar.dart';
import 'package:funet/features/flow/presentation/widgets/flow_reaction_constants.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';
import 'package:funet/features/publish/photo_video/funet_photo_video_player.dart';
import 'package:funet/features/publish/photo_video/photo_video_store.dart';

/// Short video — right-side vertical reactions (main Flow feed).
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
    final photoProject = clip.photoVideoProjectId == null
        ? null
        : PhotoVideoStore.instance.byId(clip.photoVideoProjectId!);
    final kind = clip.isShortLive
        ? FunetPublicationKind.shortLive
        : clip.isPhotoVideo
            ? FunetPublicationKind.photoVideo
            : FunetPublicationKind.flowVideo;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photoProject != null && photoProject.slides.isNotEmpty)
                  FunetPhotoVideoPlayer(
                    project: photoProject,
                    autoplay: true,
                    showControls: false,
                  )
                else
                  Image.network(clip.mediaUrl, fit: BoxFit.cover),
                _videoGradient(),
                Positioned(
                  top: 12,
                  left: 12,
                  child: PublicationTypeLabel(
                    kind: kind,
                    padding: EdgeInsets.zero,
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 12,
                  child: JarvisPublicationButton(
                    publication: FunetPublicationContext.fromFlowClip(clip),
                    size: 24,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 48,
                  bottom: 0,
                  child: _FlowMeta(clip: clip),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: FlowReactionLayout.shortRailGap),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: HomeReactionCluster(
              actions: actions,
              buttonSize: FlowReactionLayout.shortButtonSize,
              spacing: FlowReactionLayout.shortSpacing,
            ),
          ),
        ),
      ],
    );
  }
}

/// Live stream — bottom reactions (LIVE sub-feature only).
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(clip.mediaUrl, fit: BoxFit.cover),
          _videoGradient(),
          Positioned(
            top: 12,
            left: 12,
            child: _LiveBadge(durationMinutes: clip.liveDurationMinutes),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FlowLiveReactionBar(actions: actions),
                _FlowMeta(clip: clip),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _videoGradient() {
  return DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withOpacity(0.25),
          Colors.black.withOpacity(0.65),
        ],
      ),
    ),
  );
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
        color: Colors.black.withOpacity(0.45),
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
                  color: const Color(0xFFFF3B30).withOpacity(0.7),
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
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${duration}m · max ${FlowMockData.maxLiveDurationMinutes}m',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.75),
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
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
                child: const CircleAvatar(radius: 18),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FunetFollowControls(
                following: _following,
                confirmUnfollow: true,
                onFollowChanged: (v) => setState(() => _following = v),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            clip.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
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
  };
  return map[handle] ?? handle.replaceFirst('@', '');
}
