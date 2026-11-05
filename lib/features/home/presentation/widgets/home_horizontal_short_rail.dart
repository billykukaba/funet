import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/models/home_short_clip.dart';
import 'package:funet/core/models/publication_badge_kind.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/time/funet_relative_time.dart';
import 'package:funet/core/widgets/funet_feed_video.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/theme/home_content_scale.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_visual_intelligence.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_neon_frame.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Rangée horizontale de vidéos courtes (Flow / Short Live / Annonce).
///
/// Réactions visibles uniquement sur la vidéo active.
/// Dimensions = [HomeContentScale] · finition = Luxury Media / Signature.
class HomeHorizontalShortRail extends StatefulWidget {
  const HomeHorizontalShortRail({
    super.key,
    required this.clips,
    this.itemWidth = 148,
    this.itemHeight = 236,
  });

  final List<HomeShortClip> clips;
  final double itemWidth;
  final double itemHeight;

  /// Tailles responsive — [HomeContentScale].
  static ({double width, double height}) metricsFor(BuildContext context) {
    return HomeContentScale.shortRailMetrics(context);
  }

  @override
  State<HomeHorizontalShortRail> createState() =>
      _HomeHorizontalShortRailState();
}

class _HomeHorizontalShortRailState extends State<HomeHorizontalShortRail> {
  var _active = 0;
  final _controller = ScrollController();

  double get _gap => HomeContentScale.shortRailGap;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients || widget.clips.isEmpty) return;
    final offset = _controller.offset;
    final raw = ((offset + widget.itemWidth * 0.35) /
            (widget.itemWidth + _gap))
        .floor();
    final next = raw.clamp(0, widget.clips.length - 1);
    if (next != _active) setState(() => _active = next);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clips.isEmpty) return const SizedBox.shrink();
    final motion = FunetMotion.duration(context, FunetMotion.medium);
    final lead = HomeContentScale.shortRailLeadScale;

    return AnimatedSize(
      duration: motion,
      curve: FunetMotion.curve(context),
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: widget.itemHeight * lead + 10,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n is ScrollUpdateNotification) _onScroll();
            return false;
          },
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            primary: false,
            padding: const EdgeInsets.only(right: 4),
            itemCount: widget.clips.length,
            separatorBuilder: (_, __) => SizedBox(width: _gap),
            itemBuilder: (context, i) {
              final clip = widget.clips[i];
              final active = i == _active;
              final scale = i == 0 ? lead : 1.0;
              return AnimatedOpacity(
                opacity: active
                    ? HomeFunetSignature.focusPrimary
                    : HomeFunetSignature.focusTertiary,
                duration: motion,
                curve: FunetMotion.curve(context, FunetMotion.softSnap),
                child: _ShortClipCard(
                  clip: clip,
                  width: widget.itemWidth * scale,
                  height: widget.itemHeight * scale,
                  active: active,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShortClipCard extends StatelessWidget {
  const _ShortClipCard({
    required this.clip,
    required this.width,
    required this.height,
    required this.active,
  });

  final HomeShortClip clip;
  final double width;
  final double height;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final reactions = _reactionsFor(context, clip);
    final time = FunetRelativeTime.format(clip.resolvedPublishedAt);
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);

    // Famille commune, identité distincte Short Live ≠ Flow.
    final visualKind = switch (clip.kind) {
      HomeShortClipKind.announcement => HomeVisualKind.announcement,
      HomeShortClipKind.shortLive => HomeVisualKind.shortLive,
      HomeShortClipKind.flow => HomeVisualKind.video,
    };
    final tokens = HomeVisualIntelligence.tokensForKind(visualKind);
    final luxuryRail = clip.kind == HomeShortClipKind.shortLive ||
        clip.kind == HomeShortClipKind.flow ||
        clip.kind == HomeShortClipKind.announcement;
    final neonRaw = active
        ? HomeFunetSignature.momentNeonLift(tokens.neonIntensity)
        : (tokens.neonIntensity * 0.82).clamp(0.0, HomeFunetSignature.glowRest);
    final neon = luxuryRail ? neonRaw.clamp(0.0, 0.28) : neonRaw;
    final radius = BorderRadius.circular(FunetRadius.image);
    final innerRadius = luxuryRail
        ? BorderRadius.circular(
            (FunetRadius.image - 0.55)
                .clamp(8.0, FunetRadius.image)
                .toDouble(),
          )
        : radius;
    final labelColor = _labelColor(active);
    final dark = FunetAppearance.instance.isDark;

    return HomePublicationNeonFrame(
      intensity: neon,
      depthStrength: tokens.depthIntensity * (active ? 1.05 : 0.88),
      borderRadius: radius,
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: innerRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FunetFeedVideo(
                id: 'home-rail-${clip.id}',
                url: clip.mediaUrl,
                expand: true,
                forceActive: active,
                borderRadius: BorderRadius.zero,
                onDoubleTapAuthor: () => ProfileNavigation.openUsername(
                  context,
                  clip.authorUsername,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: active ? 96 : 56,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(
                            active
                                ? (luxuryRail ? 0.18 : 0.22)
                                : (luxuryRail ? 0.10 : 0.12),
                          ),
                          Colors.black.withOpacity(
                            active
                                ? (luxuryRail ? 0.56 : 0.62)
                                : (luxuryRail ? 0.42 : 0.48),
                          ),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 40,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(luxuryRail ? 0.22 : 0.28),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (luxuryRail)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 1,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(dark ? 0.08 : 0.05),
                            Colors.transparent,
                          ],
                          stops: const [0.08, 0.5, 0.92],
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 9,
                left: 9,
                right: 9,
                child: Row(
                  children: [
                    Text(
                      clip.badgeKind.label,
                      style: FunetTypography.labelSmall(color: labelColor)
                          .copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.05,
                        height: 1.1,
                        shadows: const [
                          Shadow(blurRadius: 4, color: Color(0x8A000000)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      time,
                      style: FunetTypography.labelSmall(
                        color: Colors.white.withOpacity(luxuryRail ? 0.64 : 0.58),
                      ).copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.12,
                        shadows: const [
                          Shadow(blurRadius: 4, color: Color(0x8A000000)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 9,
                right: 9,
                bottom: active ? 54 : 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      clip.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelLarge(
                        color: Colors.white.withOpacity(0.94),
                      ).copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                        height: 1.15,
                        shadows: const [
                          Shadow(blurRadius: 4, color: Color(0x8A000000)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${clip.authorUsername}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FunetTypography.labelSmall(
                        color: Colors.white.withOpacity(luxuryRail ? 0.62 : 0.55),
                      ).copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.12,
                        shadows: const [
                          Shadow(blurRadius: 4, color: Color(0x8A000000)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 4,
                right: 4,
                bottom: 8,
                child: AnimatedOpacity(
                  duration: motion,
                  curve: curve,
                  opacity: active ? 1 : 0,
                  child: IgnorePointer(
                    ignoring: !active,
                    child: Center(
                      child: HomeReactionCluster(
                        actions: reactions,
                        axis: Axis.horizontal,
                        buttonSize:
                            HomePremiumSurfaces.reactionButtonSizeRail,
                        spacing: HomePremiumSurfaces.reactionSpacingRail,
                        softShadow: false,
                        showCircle: false,
                        circleFill: HomePremiumSurfaces.reactionCircleFill,
                        circleBorder:
                            HomePremiumSurfaces.reactionCircleBorder,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _labelColor(bool active) {
    if (!active) return Colors.white.withOpacity(0.78);
    return switch (clip.kind) {
      HomeShortClipKind.shortLive =>
        FunetColorRoles.activeIndicator.withOpacity(0.62),
      HomeShortClipKind.flow => Colors.white.withOpacity(0.94),
      HomeShortClipKind.announcement => Colors.white.withOpacity(0.90),
    };
  }

  List<ReactionAction> _reactionsFor(BuildContext context, HomeShortClip clip) {
    final target = FunetContentTarget(
      id: clip.id,
      title: clip.caption,
      kind: FunetContentKind.shortVideo,
      subtitle: clip.author,
      mediaUrl: clip.mediaUrl,
    );

    if (clip.kind == HomeShortClipKind.announcement) {
      return [
        ReactionAction(
          kind: ReactionKind.favorite,
          label: '',
          onTap: () {},
        ),
        ReactionAction(
          kind: ReactionKind.comment,
          label: clip.commentLabel,
          onTap: () => FunetInteractions.openComments(context, target),
        ),
      ];
    }

    // Short Live & Flow : like / commentaire / partager uniquement.
    return [
      ReactionAction(
        kind: ReactionKind.like,
        label: clip.likeLabel,
        onTap: () {},
        onLongPress: () => FunetInteractions.openLikers(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.comment,
        label: clip.commentLabel,
        onTap: () => FunetInteractions.openComments(context, target),
      ),
      ReactionAction(
        kind: ReactionKind.share,
        label: clip.shareLabel,
        onTap: () => FunetInteractions.openShare(context, target),
      ),
    ];
  }
}
