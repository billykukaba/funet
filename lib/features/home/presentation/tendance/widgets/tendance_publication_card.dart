import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/publications/widgets/publication_type_label.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_reaction_chrome.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

/// Carte Tendance unifiée : en-tête (type + S’abonner), contenu, réactions.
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

  bool get _isFutext => publication.type == TendancePublicationType.fuwrite;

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

  FunetPublicationContext get _pubContext => FunetPublicationContext(
        publicationId: publication.id,
        kind: switch (publication.type) {
          TendancePublicationType.fuwrite => FunetPublicationKind.futext,
          TendancePublicationType.photo => FunetPublicationKind.photo,
          TendancePublicationType.video => FunetPublicationKind.video,
          TendancePublicationType.live => FunetPublicationKind.live,
          TendancePublicationType.account => FunetPublicationKind.futext,
        },
        author: publication.authorName,
        content: publication.caption,
        mediaUrl: publication.mediaUrl,
      );

  int _seedCount(int salt) {
    final h = publication.id.hashCode ^ salt;
    return 12 + (h.abs() % 980);
  }

  @override
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: widget.onTap,
      scale: 0.99,
      borderRadius: FunetRadius.postBorder,
      child: Container(
        margin: const EdgeInsets.only(bottom: FunetSpacing.m),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: FunetRadius.postBorder,
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        // Ne pas clipper la carte : l’explosion Like doit pouvoir dépasser.
        clipBehavior: Clip.none,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            if (!widget.hideReason && publication.recommendationReason != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text(
                  'Tendance #${widget.topicRank} · ${publication.recommendationReason}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ),
            _body(),
            if (publication.rankBadge != null ||
                publication.subjectBadge != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  children: [
                    if (publication.rankBadge != null)
                      Text(
                        '#${publication.rankBadge}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: FunetColorRoles.secondaryText,
                        ),
                      ),
                    if (publication.subjectBadge != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          publication.subjectBadge!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      publication.engagementLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.tertiaryText,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _isFutext
                          ? FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: HomeReactionCluster(
                                actions: FunetReactionBindings.forTarget(
                                  context,
                                  _target,
                                  likeLabel: '${_seedCount(1)}',
                                  commentLabel: '${_seedCount(2)}',
                                  shareLabel: '${_seedCount(3)}',
                                  includeViews: false,
                                ),
                                axis: Axis.horizontal,
                                buttonSize: FunetReactionChrome.homeButtonSize,
                                spacing: 8,
                              ),
                            )
                          : FunetTrendReactionBar(
                              contentId: publication.id,
                              likeCount: _seedCount(1),
                              commentCount: _seedCount(2),
                              shareCount: _seedCount(3),
                              favoriteCount: _seedCount(4),
                              onComment: () => FunetInteractions.openComments(
                                context,
                                _target,
                              ),
                              onShare: () => FunetInteractions.openShare(
                                context,
                                _target,
                              ),
                            ),
                    ),
                  ),
                  JarvisPublicationButton(
                    publication: _pubContext,
                    size: 22,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _isFutext
                    ? const PublicationTypeLabel(
                        kind: FunetPublicationKind.futext,
                        padding: EdgeInsets.zero,
                      )
                    : Text(
                        TendanceMockData.publicationTypeLabel(publication.type)
                            .toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
              ),
              if (!_isOwnContent)
                FunetFollowControls(
                  following: _following,
                  compact: true,
                  confirmUnfollow: true,
                  onFollowChanged: (v) => setState(() => _following = v),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FunetAvatar(
                imageUrl: publication.avatarUrl,
                size: FunetAvatarSizes.s,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      publication.authorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '@${publication.authorUsername}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _body() {
    switch (publication.type) {
      case TendancePublicationType.fuwrite:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              publication.caption,
              style: const TextStyle(
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      case TendancePublicationType.account:
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Text(
            publication.caption,
            style: TextStyle(color: FunetColorRoles.secondaryText),
          ),
        );
      case TendancePublicationType.live:
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (publication.mediaUrl != null)
                Image.network(publication.mediaUrl!, fit: BoxFit.cover)
              else
                const ColoredBox(color: FunetColorRoles.neutralSurfaceStrong),
              Positioned(
                left: 10,
                top: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.liveState,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'LIVE',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    publication.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      case TendancePublicationType.photo:
      case TendancePublicationType.video:
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: publication.mediaUrl != null
              ? Image.network(publication.mediaUrl!, fit: BoxFit.cover)
              : const ColoredBox(color: FunetColorRoles.neutralSurfaceStrong),
        );
    }
  }
}
