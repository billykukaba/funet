import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_reactions.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/funet_publication_identity.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_ai_preview_chip.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/publications/discovert_content.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_fusion_photos_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_home_fullscreen_page.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_ai_preview_sheet.dart';
import 'package:funet/features/home/presentation/widgets/funet_four_photo_fusion_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_fusion_photos_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_fuwrite_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_multi_photo_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_long_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_photo_publication_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_author_header.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_photo_gallery.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_with_reactions.dart';
import 'package:funet/features/home/presentation/widgets/home_vertical_mini_reactions.dart';

/// Carte publication Home → Explore (5 types FUNET).
class HomePublicationCard extends StatelessWidget {
  const HomePublicationCard({super.key, required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    final reactions = PublicationReactions.forPublication(context, post);
    final layout = HomeExploreLayout.kindFor(post);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = HomeExploreLayout.maxFeedWidth(screenWidth);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: switch (layout) {
          HomeExploreLayoutKind.longVideo => _LongVideoLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.discovert => _DiscovertLayout(
              post: post,
              reactions: reactions,
            ),
          HomeExploreLayoutKind.fuWrite => _FuWriteLayout(
              post: post,
              reactions: reactions,
              withPhoto: post.mediaUrl.trim().isNotEmpty &&
                  _fuWriteVideoDuration(post.caption) == null,
              videoDuration: _fuWriteVideoDuration(post.caption),
            ),
          HomeExploreLayoutKind.photo => _PhotoLayout(
              post: post,
              reactions: reactions,
              descriptionLength: funetPhotoDescriptionLengthFor(post.caption),
            ),
          HomeExploreLayoutKind.photoFusion => _PhotoFusionLayout(
              post: post,
              reactions: reactions,
            ),
        },
      ),
    );
  }
}

final _fuWriteDurationPattern = RegExp(r'^\d{1,2}:\d{2}$');

/// Durée `mm:ss` sur sa propre ligne → FuTexte vidéo.
String? _fuWriteVideoDuration(String caption) {
  for (final line in caption.split('\n')) {
    final text = line.trim();
    if (_fuWriteDurationPattern.hasMatch(text)) return text;
  }
  return null;
}

class _ViewsLabel extends StatelessWidget {
  const _ViewsLabel({required this.views});

  final int views;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4),
      child: Text(
        '$views vues',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withOpacity(0.55),
        ),
      ),
    );
  }
}

/// Contour bleu FUNET très fin autour d’un média (Discover / Fusion / FuTexte).
class _NeonMediaBorder extends StatelessWidget {
  const _NeonMediaBorder({
    required this.child,
    this.radius = 16,
  });

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: FunetHomeGeometry.mediaBorderColor.withValues(
            alpha: FunetHomeGeometry.mediaBorderOpacity,
          ),
          width: FunetHomeGeometry.mediaBorderWidthPx,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}

/// Publication vidéo : texte, carte verticale, lecture, durée, actions.
class _LongVideoLayout extends StatelessWidget {
  const _LongVideoLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  String get _handle {
    final slug = post.authorName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '@${slug.isEmpty ? 'funet' : slug}';
  }

  String get _relativeTime {
    const options = ['12m', '1h', '2h', '5h', '1j', '2j'];
    return options[post.id.hashCode.abs() % options.length];
  }

  String get _duration {
    final total = 8 + (post.id.hashCode.abs() % 52);
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Caption affichée — sans ligne durée pure (`mm:ss` / `h:mm:ss`).
  String get _displayCaption {
    return post.caption
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !_isDurationOnlyLine(line))
        .join('\n');
  }

  Duration get _videoDuration {
    final fromCaption = _durationFromCaption(post.caption);
    if (fromCaption != null) return fromCaption;
    return funetParseDurationLabel(_duration) ?? funetSeededDuration(post.id);
  }

  ReactionAction? _action(ReactionKind kind) {
    for (final action in reactions) {
      if (action.kind == kind) return action;
    }
    return null;
  }

  Widget _authorRow(BuildContext context) {
    final me = FunetCurrentUserStore.instance.user;
    final isMe = FunetPublicationIdentity.isPersonalCurrentUser(post, me);
    final more = _action(ReactionKind.more);

    return Row(
      children: [
        FunetAvatar(
          userId: isMe ? me.id : null,
          imageUrl: isMe ? me.profilePicture : post.authorAvatar,
          size: 40,
          onTap: () => ProfileNavigation.openPublication(context, post),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  post.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.verified,
                color: FunetColorRoles.verifiedState,
                size: 16,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  '$_handle · $_relativeTime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        _PhotoIconButton(
          icon: FunetSymbols.moreHoriz,
          color: const Color(0xFF64748B),
          onTap: more?.onTap,
        ),
      ],
    );
  }

  void _openVideoFullscreen(BuildContext context) {
    final isLong =
        !FunetHomeVideoGeometry.isUnderThirtyMinutes(_videoDuration);
    FunetHomeFullscreenPage.openPublication(
      context,
      post: post,
      type: isLong
          ? FunetHomeFullscreenType.longVideo
          : FunetHomeFullscreenType.shortVideo,
      content: FunetControllableVideo(
        videoId: 'full-${post.id}',
        scrollAutoplay: false,
        showDuration: true,
        compact: false,
        duration: _videoDuration,
        playbackMode: FunetVideoPlaybackMode.fullscreenFullPlayback,
        child: Image.network(
          post.mediaUrl,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) =>
              const ColoredBox(color: Color(0xFF0A1120)),
        ),
      ),
    );
  }

  Widget _videoSurface(
    BuildContext context, {
    required bool fillGeometry,
    bool showCaptionOverlay = true,
    BoxFit imageFit = BoxFit.cover,
  }) {
    final caption = _displayCaption;
    final lines = caption
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final overlayTitle =
        showCaptionOverlay && lines.isNotEmpty ? lines.first : '';
    final overlayBody = showCaptionOverlay && lines.length > 1
        ? lines.sublist(1).join('\n')
        : '';
    final more = _action(ReactionKind.more);

    return FunetControllableVideo(
      videoId: 'long-${post.id}',
      scrollAutoplay: true,
      showDuration: true,
      compact: true,
      duration: _videoDuration,
      onOpenFullscreen: () => _openVideoFullscreen(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            post.mediaUrl,
            fit: imageFit,
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(color: Color(0xFF0A1120));
            },
          ),
          if (overlayTitle.isNotEmpty)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 140,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x99000000),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
            ),
          if (overlayTitle.isNotEmpty)
            Positioned(
              top: 28,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  Text(
                    overlayTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  if (overlayBody.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      overlayBody,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (!fillGeometry)
            Positioned(
              bottom: 12,
              right: 12,
              child: Material(
                color: const Color(0x331D9BF0),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: more?.onTap,
                  child: const SizedBox(
                    height: 40,
                    width: 40,
                    child: Icon(
                      Icons.edit_note,
                      color: Color(0xFF1D9BF0),
                      size: 26,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Géométrie officielle Home vidéo < 30 min (identique photo courte).
  Widget _buildHomeVideoGeometry(BuildContext context) {
    final caption = _displayCaption;
    final sideReactions = HomeVerticalMiniReactions.sideActions(
      reactions,
      views: post.views,
    );
    final feedPadding = HomeExploreLayout.feedHorizontalPadding(
      MediaQuery.sizeOf(context).width,
    );
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final scale = FunetHomeVideoGeometry.scaleFor(phoneWidth);
    final height = FunetHomeVideoGeometry.videoHeight * scale;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: feedPadding > 0 ? 8 : 16),
            child: _authorRow(context),
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: feedPadding > 0 ? 8 : 16),
              child: Text(
                caption,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          Padding(
            padding: EdgeInsets.fromLTRB(
              feedPadding > 0 ? 8 : 16,
              10,
              feedPadding > 0 ? 8 : 16,
              0,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FunetAiPreviewChip(
                onTap: () => showPublicationAiPreview(
                  context,
                  post,
                  contentType: 'video',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: height,
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: phoneWidth,
              maxWidth: phoneWidth,
              child: Transform.translate(
                offset: Offset(-feedPadding, 0),
                child: SizedBox(
                  width: phoneWidth,
                  child: FunetHomeVideoPublication(
                    reactions: sideReactions,
                    video: _videoSurface(context, fillGeometry: true),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Géométrie Home vidéo longue (≥ 30 min) — structure YouTube / identité FUNET.
  Widget _buildHomeLongVideoGeometry(BuildContext context) {
    final caption = _displayCaption;
    final lines = caption
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final title = lines.isNotEmpty ? lines.first : post.authorName;
    final sideReactions = HomeVerticalMiniReactions.sideActions(
      reactions,
      views: post.views,
    );
    final feedPadding = HomeExploreLayout.feedHorizontalPadding(
      MediaQuery.sizeOf(context).width,
    );
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final scale = FunetHomeLongVideoGeometry.scaleFor(phoneWidth);
    final more = _action(ReactionKind.more);

    final me = FunetCurrentUserStore.instance.user;
    final isMe = FunetPublicationIdentity.isPersonalCurrentUser(post, me);

    // Ratio source : métadonnées URL (picsum W/H) — pas de cadre 4:3 fixe.
    final aspect = FunetHomeLongVideoGeometry.resolveAspectRatio(post.mediaUrl);
    final imageFit = FunetHomeLongVideoGeometry.imageFitFor(aspect);
    final blockHeight =
        FunetHomeLongVideoGeometry.blockHeightMeters(aspect) * scale;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        height: blockHeight,
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: phoneWidth,
          maxWidth: phoneWidth,
          maxHeight: blockHeight,
          child: Transform.translate(
            offset: Offset(-feedPadding, 0),
            child: SizedBox(
              width: phoneWidth,
              child: FunetHomeLongVideoPublication(
                aspectRatio: aspect,
                reactions: sideReactions,
                video: _videoSurface(
                  context,
                  fillGeometry: true,
                  showCaptionOverlay: false,
                  imageFit: imageFit,
                ),
                info: FunetHomeLongVideoInfoRow(
                  scale: scale,
                  avatar: FunetAvatar(
                    userId: isMe ? me.id : null,
                    imageUrl: isMe ? me.profilePicture : post.authorAvatar,
                    size: 36,
                    onTap: () =>
                        ProfileNavigation.openPublication(context, post),
                  ),
                  title: title,
                  metaLine: '${post.authorName} · $_relativeTime',
                  onMore: more?.onTap,
                ),
                belowInfo: Align(
                  alignment: Alignment.centerLeft,
                  child: FunetAiPreviewChip(
                    onTap: () => showPublicationAiPreview(
                      context,
                      post,
                      contentType: 'video',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (FunetHomeVideoGeometry.isUnderThirtyMinutes(_videoDuration)) {
      return _buildHomeVideoGeometry(context);
    }
    return _buildHomeLongVideoGeometry(context);
  }
}

bool _isDurationOnlyLine(String line) {
  return funetParseDurationLabel(line) != null ||
      _parseHourMinuteSecondLabel(line) != null;
}

Duration? _durationFromCaption(String caption) {
  for (final line in caption.split('\n')) {
    final text = line.trim();
    if (text.isEmpty) continue;
    final parsed =
        funetParseDurationLabel(text) ?? _parseHourMinuteSecondLabel(text);
    if (parsed != null) return parsed;
  }
  return null;
}

/// Parse `h:mm:ss` (vidéos longues jusqu’à 10 h).
Duration? _parseHourMinuteSecondLabel(String label) {
  final parts = label.trim().split(':');
  if (parts.length != 3) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final s = int.tryParse(parts[2]);
  if (h == null || m == null || s == null) return null;
  if (m > 59 || s > 59 || h < 0) return null;
  return Duration(hours: h, minutes: m, seconds: s);
}

class _DiscovertLayout extends StatelessWidget {
  const _DiscovertLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        HomePublicationWithReactions(
          mediaAspectRatio: 16 / 9,
          reactions: reactions,
          media: _NeonMediaBorder(
            radius: 14,
            child: DiscovertContent(
              title: post.discovertTitle ?? 'Upcoming Event',
              caption: post.caption,
              mediaUrl: post.mediaUrl,
              eventTime: post.eventTime,
            ),
          ),
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}

/// FuTexte : texte et lien. Photo ou vidéo si un média est fourni.
class _FuWriteLayout extends StatelessWidget {
  const _FuWriteLayout({
    required this.post,
    required this.reactions,
    this.withPhoto = false,
    this.videoDuration,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final bool withPhoto;
  final String? videoDuration;

  bool get _withVideo => videoDuration != null;

  FunetFuWriteMediaKind get _mediaKind {
    if (_withVideo) return FunetFuWriteMediaKind.video;
    if (withPhoto) return FunetFuWriteMediaKind.photo;
    return FunetFuWriteMediaKind.none;
  }

  static const _muted = Color(0xFF71767B);
  static const _link = Color(0xFF1D9BF0);
  static const _gold = Color(0xFFE7B820);
  static final _linkPattern = RegExp(
    r'(https?://\S+|(?:[\w-]+\.)+[\w-]+(?:/\S*)?)',
  );

  String get _handle {
    final slug = post.authorName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '@${slug.isEmpty ? 'funet' : slug}';
  }

  String get _relativeTime {
    const options = ['12m', '1h', '2h', '5h', '1j', '2j'];
    return options[post.id.hashCode.abs() % options.length];
  }

  ({String body, String? link, String? banner, String? source}) get _copy {
    final lines = post.caption
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    String? link;
    String? source;
    final bodyLines = <String>[];
    for (final line in lines) {
      if (_withVideo && _fuWriteDurationPattern.hasMatch(line)) {
        continue;
      } else if (withPhoto && line.toLowerCase().startsWith('from ')) {
        source = line;
      } else if (!withPhoto &&
          !_withVideo &&
          link == null &&
          _linkPattern.hasMatch(line) &&
          line.length < 80 &&
          !line.contains(' ')) {
        link = line;
      } else {
        bodyLines.add(line);
      }
    }
    String? banner;
    if (withPhoto && bodyLines.length >= 2 && bodyLines.last.length <= 90) {
      banner = bodyLines.removeLast();
    }
    return (
      body: bodyLines.join('\n'),
      link: link,
      banner: banner,
      source: source,
    );
  }

  ReactionAction? _action(ReactionKind kind) {
    for (final action in reactions) {
      if (action.kind == kind) return action;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final me = FunetCurrentUserStore.instance.user;
    final isMe = FunetPublicationIdentity.isPersonalCurrentUser(post, me);
    final copy = _copy;
    final more = _action(ReactionKind.more);
    final mediaKind = _mediaKind;

    return LayoutBuilder(
      builder: (context, constraints) {
        final layoutWidth = constraints.maxWidth;
        final scale = FunetFuWriteGeometry.scaleFor(layoutWidth);

        assert(
          FunetFuWriteGeometry.validateGeometry(),
          'FUNET FuWrite geometry is invalid.',
        );

        final leftMargin = FunetFuWriteGeometry.leftMargin * scale;
        final avatar = FunetFuWriteGeometry.avatarSize * scale;
        final gutter = FunetFuWriteGeometry.gutter * scale;
        final contentW = FunetFuWriteGeometry.contentWidth * scale;
        final rightMargin = FunetFuWriteGeometry.rightMargin * scale;
        final textToMedia = FunetFuWriteGeometry.textToMediaGap * scale;
        final mediaToActions = FunetFuWriteGeometry.mediaToActionsGap * scale;
        final textToActions = FunetFuWriteGeometry.textToActionsGap * scale;
        final corner = FunetFuWriteGeometry.mediaCornerRadius * scale;
        final mediaH =
            FunetFuWriteGeometry.mediaHeightFor(mediaKind) * scale;

        return Container(
          width: layoutWidth,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF2F3336), width: 0.5),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(leftMargin, 12, rightMargin, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FunetAvatar(
                  userId: isMe ? me.id : null,
                  imageUrl: isMe ? me.profilePicture : post.authorAvatar,
                  size: avatar,
                  onTap: () =>
                      ProfileNavigation.openPublication(context, post),
                ),
                SizedBox(width: gutter),
                SizedBox(
                  width: contentW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: () => ProfileNavigation.openPublication(
                                context,
                                post,
                              ),
                              child: Text(
                                post.authorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            size: 16,
                            color:
                                _withVideo ? const Color(0xFFE7E9EA) : _gold,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '$_handle · $_relativeTime',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          _PhotoIconButton(
                            icon: FunetSymbols.moreHoriz,
                            color: _muted,
                            onTap: more?.onTap,
                          ),
                        ],
                      ),
                      if (copy.body.isNotEmpty)
                        _FuWriteExpandableText(
                          text: copy.body,
                          showMore: _withVideo,
                        ),
                      if (!withPhoto && !_withVideo && copy.link != null)
                        GestureDetector(
                          onTap: () => ProfileNavigation.openPublication(
                            context,
                            post,
                          ),
                          child: Text(
                            copy.link!,
                            style: const TextStyle(
                              color: _link,
                              fontSize: 15,
                              height: 1.3,
                            ),
                          ),
                        ),
                      if (withPhoto) ...[
                        SizedBox(height: textToMedia),
                        _NeonMediaBorder(
                          radius: corner,
                          child: SizedBox(
                            height: mediaH,
                            width: contentW,
                            child: Stack(
                              alignment: Alignment.bottomLeft,
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  post.mediaUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const ColoredBox(
                                      color: Color(0xFF2F3336),
                                      child: Center(
                                        child: FunetIcon(
                                          FunetSymbols.gridView,
                                          color: Colors.white54,
                                          size: 28,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                if (copy.banner != null)
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: ColoredBox(
                                      color: const Color(0x99000000),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: Text(
                                            copy.banner!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (copy.source != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            copy.source!,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                        SizedBox(height: mediaToActions),
                      ],
                      if (_withVideo) ...[
                        SizedBox(height: textToMedia),
                        _NeonMediaBorder(
                          radius: corner,
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: Color(0xFF16181C),
                            ),
                            child: SizedBox(
                              height: mediaH,
                              width: contentW,
                              child: FunetControllableVideo(
                                videoId: 'fuwrite-${post.id}',
                                scrollAutoplay: true,
                                showDuration: true,
                                compact: true,
                                duration:
                                    funetParseDurationLabel(videoDuration) ??
                                        funetSeededDuration(post.id),
                                child: Image.network(
                                  post.mediaUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const ColoredBox(
                                      color: Color(0xFF16181C),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: mediaToActions),
                      ],
                      if (mediaKind == FunetFuWriteMediaKind.none)
                        SizedBox(height: textToActions),
                      FunetHomeReactionRow.fromActions(
                        reactions,
                        scale: scale,
                        leftInsetMeters: 0,
                        showCircle: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FuWriteExpandableText extends StatefulWidget {
  const _FuWriteExpandableText({
    required this.text,
    this.showMore = false,
  });

  final String text;
  final bool showMore;

  @override
  State<_FuWriteExpandableText> createState() => _FuWriteExpandableTextState();
}

class _FuWriteExpandableTextState extends State<_FuWriteExpandableText> {
  static const _limit = 180;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: Color(0xFFE7E9EA),
      fontSize: 15,
      height: 1.3,
    );
    final needsMore = widget.showMore && widget.text.length > _limit;
    if (!needsMore || _expanded) {
      return Text(widget.text, style: style);
    }
    final cut = widget.text.substring(0, _limit).trimRight();
    return RichText(
      text: TextSpan(
        style: style,
        children: [
          TextSpan(text: '$cut '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () => setState(() => _expanded = true),
              child: const Text(
                'Show more',
                style: TextStyle(
                  color: Color(0xFF1D9BF0),
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Publication d’une seule photo.
///
/// [longForm] : légende complète, lien coloré, titre en bas de l’image.
/// Sinon : deux lignes maximum, image seule.
class _PhotoLayout extends StatelessWidget {
  const _PhotoLayout({
    required this.post,
    required this.reactions,
    required this.descriptionLength,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetPhotoDescriptionLength descriptionLength;

  bool get longForm => descriptionLength == FunetPhotoDescriptionLength.long;

  FunetPhotoDescriptionType get _geometryType => switch (descriptionLength) {
        FunetPhotoDescriptionLength.short => FunetPhotoDescriptionType.short,
        FunetPhotoDescriptionLength.medium => FunetPhotoDescriptionType.medium,
        FunetPhotoDescriptionLength.long => FunetPhotoDescriptionType.multiple,
      };

  static final _linkPattern = RegExp(
    r'(https?://\S+|(?:[\w-]+\.)+[\w-]+/\S+)',
  );

  ({String body, String? headline}) get _copy {
    if (!longForm) {
      return (body: post.caption.trim(), headline: null);
    }
    final lines = post.caption
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length >= 2) {
      final last = lines.last;
      final lastIsLink = _linkPattern.hasMatch(last) && last.length < 80;
      if (!lastIsLink && last.length <= 120) {
        return (
          body: lines.sublist(0, lines.length - 1).join('\n'),
          headline: last,
        );
      }
    }
    final text = post.caption.trim();
    final cut = text.length > 90 ? 90 : text.length;
    return (body: text, headline: text.substring(0, cut));
  }

  List<InlineSpan> _captionSpans(String body) {
    const base = TextStyle(
      color: Colors.white,
      fontSize: 15,
      height: 1.3,
    );
    final linkStyle = TextStyle(color: Colors.blue[400], fontSize: 15, height: 1.3);
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _linkPattern.allMatches(body)) {
      if (match.start > start) {
        spans.add(TextSpan(text: body.substring(start, match.start), style: base));
      }
      spans.add(TextSpan(text: match.group(0), style: linkStyle));
      start = match.end;
    }
    if (start < body.length) {
      spans.add(TextSpan(text: body.substring(start), style: base));
    }
    if (spans.isEmpty) {
      spans.add(TextSpan(text: body, style: base));
    }
    return spans;
  }

  String get _handle {
    final slug = post.authorName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '@${slug.isEmpty ? 'funet' : slug}';
  }

  String get _relativeTime {
    const options = ['12m', '1h', '2h', '5h', '1j', '2j'];
    return options[post.id.hashCode.abs() % options.length];
  }

  ReactionAction? _action(ReactionKind kind) {
    for (final action in reactions) {
      if (action.kind == kind) return action;
    }
    return null;
  }

  Widget _authorHeader(BuildContext context) {
    final me = FunetCurrentUserStore.instance.user;
    final isMe = FunetPublicationIdentity.isPersonalCurrentUser(post, me);
    final more = _action(ReactionKind.more);

    return Row(
      children: [
        FunetAvatar(
          userId: isMe ? me.id : null,
          imageUrl: isMe ? me.profilePicture : post.authorAvatar,
          size: 40,
          onTap: () => ProfileNavigation.openPublication(context, post),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: () => ProfileNavigation.openPublication(context, post),
                  child: Text(
                    post.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.verified,
                color: longForm
                    ? Colors.amber[600]
                    : FunetColorRoles.verifiedState,
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '$_handle · $_relativeTime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        _PhotoIconButton(
          icon: FunetSymbols.moreHoriz,
          color: const Color(0xFF64748B),
          onTap: more?.onTap,
        ),
      ],
    );
  }

  void _openPhotoFullscreen(BuildContext context) {
    FunetHomeFullscreenPage.openPublication(
      context,
      post: post,
      type: FunetHomeFullscreenType.photo,
      content: InteractiveViewer(
        minScale: 1,
        maxScale: 3,
        child: Center(
          child: Image.network(
            post.mediaUrl,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) =>
                const ColoredBox(color: Color(0xFF0A1120)),
          ),
        ),
      ),
    );
  }

  Widget _photoImage(
    BuildContext context, {
    required bool withHeadline,
    String? headline,
  }) {
    return FunetPressable(
      scale: FunetMotion.pressScale,
      onTap: () => _openPhotoFullscreen(context),
      child: Stack(
        alignment: Alignment.bottomLeft,
        fit: StackFit.expand,
        children: [
          Image.network(
            post.mediaUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(
                color: Color(0xFF0A1120),
                child: Center(
                  child: FunetIcon(
                    FunetSymbols.gridView,
                    color: Colors.white54,
                    size: 28,
                  ),
                ),
              );
            },
          ),
          if (withHeadline && headline != null) ...[
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 120,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC000000),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                headline,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _descriptionWidget(String caption) {
    if (caption.isEmpty) return const SizedBox.shrink();
    return switch (descriptionLength) {
      FunetPhotoDescriptionLength.long => RichText(
          text: TextSpan(children: _captionSpans(caption)),
        ),
      FunetPhotoDescriptionLength.medium => Text(
          caption,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.3,
          ),
        ),
      FunetPhotoDescriptionLength.short => Text(
          caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            height: 1.3,
          ),
        ),
    };
  }

  /// Formes 1 · 2 · 3 — géométrie photo X (présence) · structure FUNET.
  Widget _buildPhotoGeometry(BuildContext context) {
    final copy = _copy;
    final caption = copy.body;
    final sideReactions = HomeVerticalMiniReactions.sideActions(
      reactions,
      views: post.views,
    );
    final feedPadding = HomeExploreLayout.feedHorizontalPadding(
      MediaQuery.sizeOf(context).width,
    );
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final type = _geometryType;
    final heightMeters = funetPhotoPublicationHeight(type);
    final scale = FunetHomeGeometry.scaleFor(phoneWidth);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: feedPadding > 0 ? 8 : 16),
            child: _authorHeader(context),
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: feedPadding > 0 ? 8 : 16),
              child: _descriptionWidget(caption),
            ),
          ],
          Padding(
            padding: EdgeInsets.fromLTRB(
              feedPadding > 0 ? 8 : 16,
              10,
              feedPadding > 0 ? 8 : 16,
              0,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FunetAiPreviewChip(
                onTap: () => showPublicationAiPreview(
                  context,
                  post,
                  contentType: 'photo',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: heightMeters * scale,
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: phoneWidth,
              maxWidth: phoneWidth,
              child: Transform.translate(
                offset: Offset(-feedPadding, 0),
                child: SizedBox(
                  width: phoneWidth,
                  child: FunetSinglePhotoGeometry(
                    type: type,
                    reactions: sideReactions,
                    photo: _photoImage(
                      context,
                      withHeadline: longForm,
                      headline: copy.headline,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _buildPhotoGeometry(context);
}

class _PhotoIconButton extends StatelessWidget {
  const _PhotoIconButton({
    required this.icon,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FunetIcon(icon, color: color, size: 22),
      ),
    );
  }
}

/// Fusion Home — exactement 4 photos (grille 2 × 2).
class _FourPhotoLayout extends StatelessWidget {
  const _FourPhotoLayout({
    required this.post,
    required this.imageUrls,
    required this.reactions,
  });

  final Publication post;
  final List<String> imageUrls;
  final List<ReactionAction> reactions;

  void _openFullscreen(BuildContext context, int index) {
    FunetFusionPhotosFullscreenPage.open(
      context,
      post: post,
      imageUrls: imageUrls,
      initialIndex: index,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sideReactions = HomeVerticalMiniReactions.sideActions(
      reactions,
      views: post.views,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: FunetAiPreviewChip(
            onTap: () => showPublicationAiPreview(
              context,
              post,
              contentType: 'photo',
            ),
          ),
        ),
        FunetFourPhotoMedia(
          imageUrls: imageUrls,
          reactions: sideReactions,
          onOpen: () => _openFullscreen(context, 0),
          onPhotoTap: (index) => _openFullscreen(context, index),
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}

/// FORMAT A — 3 photos : gauche 50×100 % · droite 2× (50×50 %).
class _ThreePhotoLayout extends StatelessWidget {
  const _ThreePhotoLayout({
    required this.post,
    required this.imageUrls,
    required this.reactions,
  });

  final Publication post;
  final List<String> imageUrls;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return _MultiPhotoPublicationShell(
      post: post,
      reactions: reactions,
      kind: FunetMultiPhotoKind.three,
      mediaBuilder: (context, scale, contentW, contentH, sep, radius) {
        final cellW = FunetMultiPhotoGeometry.cellWidth(scale);
        final rightH = FunetMultiPhotoGeometry.rightCellHeight(scale);
        // Clip extérieur ; coins de jonction arrondis par cellule.
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            width: contentW,
            height: contentH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: cellW,
                  height: contentH,
                  child: _SplitPhotoTile(
                    url: imageUrls[0],
                    borderRadius:
                        FunetPhotoGridCellRadii.threeLeft(radius, radius),
                    onTap: () =>
                        ProfileNavigation.openPublication(context, post),
                  ),
                ),
                FunetPhotoGridGap(
                  size: sep,
                  color: Colors.transparent,
                ),
                SizedBox(
                  width: cellW,
                  height: contentH,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: cellW,
                        height: rightH,
                        child: _SplitPhotoTile(
                          url: imageUrls[1],
                          borderRadius: FunetPhotoGridCellRadii.threeRightTop(
                            radius,
                            radius,
                          ),
                          onTap: () => ProfileNavigation.openPublication(
                            context,
                            post,
                          ),
                        ),
                      ),
                      FunetPhotoGridGap(
                        size: sep,
                        axis: Axis.vertical,
                        color: Colors.transparent,
                      ),
                      SizedBox(
                        width: cellW,
                        height: rightH,
                        child: _SplitPhotoTile(
                          url: imageUrls[2],
                          borderRadius:
                              FunetPhotoGridCellRadii.threeRightBottom(
                            radius,
                            radius,
                          ),
                          onTap: () => ProfileNavigation.openPublication(
                            context,
                            post,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// FORMAT B — 2 photos côte à côte (cadre inset 7,36 × 7,36).
class _TwoPhotoLayout extends StatelessWidget {
  const _TwoPhotoLayout({
    required this.post,
    required this.imageUrls,
    required this.reactions,
  });

  final Publication post;
  final List<String> imageUrls;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return _MultiPhotoPublicationShell(
      post: post,
      reactions: reactions,
      kind: FunetMultiPhotoKind.two,
      mediaBuilder: (context, scale, contentW, contentH, sep, radius) {
        final cellW =
            FunetMultiPhotoGeometry.cellWidthFor(FunetMultiPhotoKind.two, scale);
        // Clip extérieur ; coins de jonction arrondis par cellule.
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            width: contentW,
            height: contentH,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: cellW,
                  height: contentH,
                  child: _SplitPhotoTile(
                    url: imageUrls[0],
                    borderRadius:
                        FunetPhotoGridCellRadii.twoLeft(radius, radius),
                    onTap: () =>
                        ProfileNavigation.openPublication(context, post),
                  ),
                ),
                FunetPhotoGridGap(
                  size: sep,
                  color: Colors.transparent,
                ),
                SizedBox(
                  width: cellW,
                  height: contentH,
                  child: _SplitPhotoTile(
                    url: imageUrls[1],
                    borderRadius:
                        FunetPhotoGridCellRadii.twoRight(radius, radius),
                    onTap: () =>
                        ProfileNavigation.openPublication(context, post),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Coquille multi-photo — cadres inset (2 = 7,36 · 3 = 7,44).
class _MultiPhotoPublicationShell extends StatelessWidget {
  const _MultiPhotoPublicationShell({
    required this.post,
    required this.reactions,
    required this.mediaBuilder,
    this.kind = FunetMultiPhotoKind.three,
  });

  final Publication post;
  final List<ReactionAction> reactions;
  final FunetMultiPhotoKind kind;
  final Widget Function(
    BuildContext context,
    double scale,
    double contentW,
    double contentH,
    double separator,
    double radius,
  ) mediaBuilder;

  @override
  Widget build(BuildContext context) {
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final feedPadding =
        HomeExploreLayout.feedHorizontalPadding(phoneWidth);
    final scale = FunetMultiPhotoGeometry.scaleFor(phoneWidth);
    assert(
      FunetMultiPhotoGeometry.validateGeometry(),
      'FUNET multi-photo geometry is invalid.',
    );

    final contentW = FunetMultiPhotoGeometry.mediaWidthFor(kind) * scale;
    final contentH = FunetMultiPhotoGeometry.mediaHeightFor(kind) * scale;
    final leftInset = FunetMultiPhotoGeometry.leftInsetFor(kind) * scale;
    final rightMargin = FunetMultiPhotoGeometry.rightMarginFor(kind) * scale;
    final sep = FunetMultiPhotoGeometry.separator * scale;
    final radius = FunetMultiPhotoGeometry.cornerRadius * scale;
    final actionsGap = FunetMultiPhotoGeometry.mediaToActionsGap * scale;
    final headerPad = feedPadding > 0 ? 8.0 : 16.0;
    // Compense le padding feed pour aligner les réactions au cadre inset.
    final reactionPadPx =
        (leftInset - feedPadding).clamp(0.0, double.infinity);

    Widget media = mediaBuilder(
      context,
      scale,
      contentW,
      contentH,
      sep,
      radius,
    );

    final mediaSlot = SizedBox(
      height: contentH,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: phoneWidth,
        maxWidth: phoneWidth,
        child: Transform.translate(
          offset: Offset(-feedPadding, 0),
          child: SizedBox(
            width: phoneWidth,
            height: contentH,
            child: Padding(
              padding: EdgeInsets.only(
                left: leftInset,
                right: rightMargin,
              ),
              child: media,
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: headerPad),
          child: HomeAuthorHeader(post: post),
        ),
        const SizedBox(height: 10),
        mediaSlot,
        SizedBox(height: actionsGap),
        Padding(
          padding: EdgeInsets.only(left: reactionPadPx),
          child: FunetHomeReactionRow.fromActions(
            HomeVerticalMiniReactions.sideActions(
              reactions,
              views: post.views,
            ),
            scale: scale,
            leftInsetMeters: 0,
            showCircle: false,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: headerPad),
          child: _ViewsLabel(views: post.views),
        ),
      ],
    );
  }
}

class _SplitPhotoTile extends StatelessWidget {
  const _SplitPhotoTile({
    required this.url,
    required this.onTap,
    this.borderRadius = BorderRadius.zero,
  });

  final String url;
  final VoidCallback onTap;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    // Fond transparent : aucun gris/clair ne masque le feed dans les interstices.
    return FunetPhotoGridCellClip(
      borderRadius: borderRadius,
      child: GestureDetector(
        onTap: onTap,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return const ColoredBox(
              color: Color(0xFF1A2332),
              child: Center(
                child: FunetIcon(
                  FunetSymbols.gridView,
                  size: 36,
                  color: Colors.white54,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Fusion Photos Home : ≥ 5 — grille 2|3, badge +N si total > 5.
class _ManyPhotoLayout extends StatelessWidget {
  const _ManyPhotoLayout({
    required this.post,
    required this.imageUrls,
    required this.reactions,
  });

  final Publication post;
  final List<String> imageUrls;
  final List<ReactionAction> reactions;

  void _openFullscreen(BuildContext context, int index) {
    FunetFusionPhotosFullscreenPage.open(
      context,
      post: post,
      imageUrls: imageUrls,
      initialIndex: index,
    );
  }

  @override
  Widget build(BuildContext context) {
    final phoneWidth = MediaQuery.sizeOf(context).width;
    final feedPadding =
        HomeExploreLayout.feedHorizontalPadding(phoneWidth);
    final scale = FunetFusionGeometry.scaleFor(phoneWidth);
    final mediaH = FunetFusionGeometry.mediaHeight * scale;
    final leftInset = FunetFusionGeometry.leftInsetFor(phoneWidth);
    final rightMargin = FunetFusionGeometry.rightMarginFor(phoneWidth);
    final radius = FunetFusionGeometry.cornerRadiusFor(phoneWidth);
    final gap = FunetFourPhotoFusionGeometry.contentReactionGap * scale;
    final headerPad = feedPadding > 0 ? 8.0 : 16.0;
    final reactionPadPx =
        (leftInset - feedPadding).clamp(0.0, double.infinity);
    final sideReactions = HomeVerticalMiniReactions.sideActions(
      reactions,
      views: post.views,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: headerPad),
          child: HomeAuthorHeader(post: post),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(headerPad, 8, headerPad, 8),
          child: FunetAiPreviewChip(
            onTap: () => showPublicationAiPreview(
              context,
              post,
              contentType: 'photo',
            ),
          ),
        ),
        SizedBox(
          height: mediaH,
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: phoneWidth,
            maxWidth: phoneWidth,
            child: Transform.translate(
              offset: Offset(-feedPadding, 0),
              child: SizedBox(
                width: phoneWidth,
                height: mediaH,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: leftInset,
                    right: rightMargin,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _openFullscreen(context, 0),
                        child: FunetFusionPhotosMedia(
                          imageUrls: imageUrls,
                          onPhotoTap: (index) =>
                              _openFullscreen(context, index),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: gap),
        Padding(
          padding: EdgeInsets.only(left: reactionPadPx),
          child: FunetFourPhotoReactionRow.fromActions(
            sideReactions,
            scale: scale,
            leftInsetMeters: 0,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: headerPad),
          child: _ViewsLabel(views: post.views),
        ),
      ],
    );
  }
}

class _PhotoFusionLayout extends StatelessWidget {
  const _PhotoFusionLayout({required this.post, required this.reactions});

  final Publication post;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    final urls = HomeExploreLayout.galleryUrlsFor(post);
    if (urls.length == 4) {
      return _FourPhotoLayout(
        post: post,
        imageUrls: urls,
        reactions: reactions,
      );
    }
    if (urls.length == 3) {
      return _ThreePhotoLayout(
        post: post,
        imageUrls: urls,
        reactions: reactions,
      );
    }
    if (urls.length == 2) {
      return _TwoPhotoLayout(
        post: post,
        imageUrls: urls,
        reactions: reactions,
      );
    }
    if (urls.length >= 5) {
      return _ManyPhotoLayout(post: post, imageUrls: urls, reactions: reactions);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAuthorHeader(post: post),
        _NeonMediaBorder(
          radius: 12,
          child: HomePhotoGallery(
            imageUrls: urls,
            onOpen: () => ProfileNavigation.openPublication(context, post),
          ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final scale = FunetHomeGeometry.scaleFor(
              MediaQuery.sizeOf(context).width,
            );
            return FunetHomeReactionRow.fromActions(
              reactions,
              scale: scale,
              showCircle: false,
            );
          },
        ),
        _ViewsLabel(views: post.views),
      ],
    );
  }
}
