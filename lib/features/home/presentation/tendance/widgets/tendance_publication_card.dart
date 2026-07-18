import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Carte publication Tendance — conserve une identité visuelle par type.
class TendancePublicationCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return FunetPressable(
      onTap: onTap,
      scale: 0.99,
      borderRadius: FunetRadius.postBorder,
      child: Container(
        margin: const EdgeInsets.only(bottom: FunetSpacing.m),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: FunetRadius.postBorder,
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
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
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '@${publication.authorUsername}',
                          style: TextStyle(
                            fontSize: 12,
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _TypeChip(type: publication.type),
                ],
              ),
            ),
            if (!hideReason && publication.recommendationReason != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text(
                  'Tendance #$topicRank · ${publication.recommendationReason}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ),
            _body(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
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
                    Text(
                      publication.subjectBadge!,
                      style: TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.secondaryText,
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
          ],
        ),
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
              style: const TextStyle(fontSize: 15, height: 1.35),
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
                ColoredBox(color: FunetColorRoles.neutralSurfaceStrong),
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
      case TendancePublicationType.video:
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (publication.mediaUrl != null)
                Image.network(publication.mediaUrl!, fit: BoxFit.cover)
              else
                ColoredBox(color: FunetColorRoles.neutralSurfaceStrong),
              Center(
                child: FunetIcon(
                  FunetSymbols.playCircle,
                  size: 40,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        );
      case TendancePublicationType.photo:
        return AspectRatio(
          aspectRatio: 1,
          child: publication.mediaUrl != null
              ? Image.network(publication.mediaUrl!, fit: BoxFit.cover)
              : ColoredBox(color: FunetColorRoles.neutralSurfaceStrong),
        );
    }
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type});
  final TendancePublicationType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        TendanceMockData.publicationTypeLabel(type),
        style: TextStyle(
          fontSize: 11,
          color: FunetColorRoles.secondaryText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
