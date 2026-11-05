import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_ai_preview_chip.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_ai_preview_sheet.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

/// Publication Tendance :
/// photo unique : géométrie Découvrir partagée · autres médias 16:9 ·
/// FuWrite inchangé · profil · description · Aperçu IA + réactions.
class TendancePublicationCard extends StatefulWidget {
  const TendancePublicationCard({
    super.key,
    required this.publication,
    required this.topicRank,
    this.hideReason = false,
    this.onTap,
  });

  final TendancePublication publication;
  final int topicRank;
  final bool hideReason;
  final VoidCallback? onTap;

  @override
  State<TendancePublicationCard> createState() =>
      _TendancePublicationCardState();
}

class _TendancePublicationCardState extends State<TendancePublicationCard> {
  var _following = false;

  TendancePublication get publication => widget.publication;

  bool get _isOwnContent {
    final me = MockData.currentUser.username.toLowerCase();
    return publication.authorUsername.toLowerCase() == me;
  }

  bool get _isFuWrite =>
      publication.type == TendancePublicationType.fuwrite;

  bool get _isTextOnly =>
      publication.type == TendancePublicationType.fuwrite ||
      publication.type == TendancePublicationType.account;

  FunetContentTarget get _target => FunetContentTarget(
        id: publication.id,
        title: publication.caption,
        kind: switch (publication.type) {
          TendancePublicationType.live => FunetContentKind.live,
          TendancePublicationType.fuwrite => FunetContentKind.fuText,
          TendancePublicationType.video => FunetContentKind.shortVideo,
          _ => FunetContentKind.publication,
        },
        subtitle: publication.authorName,
        mediaUrl: publication.mediaUrl,
      );

  int _seedCount(int salt) {
    final h = publication.id.hashCode ^ salt;
    return 12 + (h.abs() % 980);
  }

  TendanceTopic? get _topic =>
      TendanceMockData.topicById(publication.topicId);

  String get _subtitle {
    if (publication.type == TendancePublicationType.live) {
      return 'Live Session';
    }
    return TendanceMockData.publicationTypeLabel(publication.type);
  }

  void _openMore() {
    final topic = _topic;
    if (topic == null) return;
    TendanceNav.showMore(context, topic);
  }

  void _openAiPreview() {
    final topic = _topic;
    showTendanceAiPreview(
      context,
      publication,
      topic: topic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // FuWrite : forme inchangée (carte classique).
    if (_isFuWrite) {
      return _fuWriteCard();
    }

    // Autres publications Tendance : pleine largeur 16:9, collées aux bords.
    return Container(
      width: double.infinity,
      margin: EdgeInsets.zero,
      decoration: const BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        border: Border(
          bottom: BorderSide(
            color: FunetColorRoles.neutralBorderSubtle,
            width: 6,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _profileHeader(),
          if (!widget.hideReason &&
              publication.recommendationReason != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
              child: Text(
                'Tendance #${widget.topicRank} · ${publication.recommendationReason}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ),
          _description(),
          const SizedBox(height: 12),
          if (!_isTextOnly) _mediaBody() else _textOnlyBody(),
          _interactionsRow(),
        ],
      ),
    );
  }

  /// FuWrite invariable — ancienne carte avec marges / coins.
  Widget _fuWriteCard() {
    final maxWidth =
        MediaQuery.sizeOf(context).width > 600 ? 550.0 : double.infinity;

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          margin: const EdgeInsets.only(
            left: FunetSpacing.s,
            right: FunetSpacing.s,
            bottom: FunetSpacing.m,
          ),
          decoration: BoxDecoration(
            color: FunetColorRoles.neutralSurface,
            borderRadius: FunetRadius.postBorder,
            border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _profileHeader(),
              if (!widget.hideReason &&
                  publication.recommendationReason != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: Text(
                    'Tendance #${widget.topicRank} · ${publication.recommendationReason}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: FunetColorRoles.tertiaryText,
                    ),
                  ),
                ),
              _description(),
              const SizedBox(height: 8),
              _interactionsRow(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          FunetAvatar(
            imageUrl: publication.avatarUrl,
            size: FunetAvatarSizes.s,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  publication.authorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  _subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ],
            ),
          ),
          if (!_isOwnContent)
            FunetFollowControls(
              following: _following,
              compact: true,
              confirmUnfollow: true,
              onFollowChanged: (v) => setState(() => _following = v),
            ),
          IconButton(
            tooltip: 'Plus',
            onPressed: _openMore,
            icon: const FunetIcon(
              FunetSymbols.moreVert,
              color: FunetColorRoles.neutralIcon,
            ),
          ),
        ],
      ),
    );
  }

  Widget _description() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Text(
        publication.caption,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: FunetColorRoles.secondaryText,
          fontSize: 14,
          height: 1.3,
        ),
      ),
    );
  }

  Widget _textOnlyBody() {
    return InkWell(
      onTap: widget.onTap,
      child: const SizedBox(height: 4),
    );
  }

  Widget _mediaBody() {
    final duration = funetParseDurationLabel(publication.durationLabel) ??
        funetSeededDuration(publication.id);
    final isLive = publication.type == TendancePublicationType.live;
    final isPhoto = publication.type == TendancePublicationType.photo;

    final media = publication.mediaUrl != null
        ? Image.network(
            publication.mediaUrl!,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(
                color: FunetColorRoles.neutralSurfaceStrong,
              );
            },
          )
        : const ColoredBox(color: FunetColorRoles.neutralSurfaceStrong);

    // Photo unique : cadre Découvrir (centré, plus large que Home).
    if (isPhoto) {
      return FunetDiscoverSinglePhotoGeometry(
        photo: InkWell(
          onTap: widget.onTap,
          child: ColoredBox(
            color: Colors.black,
            child: media,
          ),
        ),
      );
    }

    // Vidéo / Live : pleine largeur 16:9 (inchangé).
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: FunetControllableVideo(
          videoId: 'tendance-${publication.id}',
          showDuration: true,
          compact: true,
          duration: duration,
          child: Stack(
            fit: StackFit.expand,
            children: [
              media,
              if (isLive)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: FunetColorRoles.liveState,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'LIVE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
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

  Widget _interactionsRow() {
    // Zone réactions seule : alignée à droite, séparée du chip,
    // non collée au bord — structure publication inchangée.
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
      child: Row(
        children: [
          FunetAiPreviewChip(onTap: _openAiPreview),
          const SizedBox(width: 28),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: FunetTrendReactionBar(
                  likeCount: _seedCount(1),
                  commentCount: _seedCount(2),
                  shareCount: _seedCount(3),
                  downloadCount: _seedCount(4),
                  contentId: publication.id,
                  onComment: () => FunetInteractions.openComments(
                    context,
                    _target,
                  ),
                  onShare: () =>
                      FunetInteractions.openShare(context, _target),
                  onDownload: () => FunetInteractions.downloadContent(
                    context,
                    _target,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
