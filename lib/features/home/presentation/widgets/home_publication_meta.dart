import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_badge_kind.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/time/funet_relative_time.dart';
import 'package:funet/features/home/presentation/theme/home_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_visual_scope.dart';

/// Métadonnées éditoriales — type · date (niveau 2, sous le créateur).
///
/// Labels inchangés ; finition premium discrète.
class HomePublicationMeta extends StatelessWidget {
  const HomePublicationMeta({
    super.key,
    required this.post,
    this.compact = false,
  });

  final Publication post;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final kind = post.resolvedBadgeKind;
    final time = FunetRelativeTime.format(post.resolvedPublishedAt);
    final liveHint = post.liveHeldAt != null
        ? ' · Direct ${FunetRelativeTime.format(post.liveHeldAt!)}'
        : '';
    final tokens = HomeVisualScope.of(context);
    final labelColor = switch (kind) {
      PublicationBadgeKind.livePast => FunetColorRoles.activeIndicator
          .withOpacity(0.68 + 0.12 * tokens.accentIntensity),
      PublicationBadgeKind.announcement => HomePremiumSurfaces.typeLabel
          .withOpacity(0.92 + 0.08 * tokens.accentIntensity),
      PublicationBadgeKind.discovert => HomePremiumSurfaces.typeLabel
          .withOpacity(0.88 + 0.08 * tokens.accentIntensity),
      _ => HomePremiumSurfaces.typeLabel,
    };

    final labelSize = compact
        ? HomePremiumSurfaces.metaLabelSize - 0.5
        : HomePremiumSurfaces.metaLabelSize;
    final timeSize = compact
        ? HomePremiumSurfaces.metaTimeSize - 0.5
        : HomePremiumSurfaces.metaTimeSize;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 2 : 4,
        0,
        4,
        compact ? 2 : 4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            kind.label,
            style: TextStyle(
              fontSize: labelSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.15,
              height: 1.1,
              color: labelColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '·',
              style: TextStyle(
                fontSize: timeSize,
                fontWeight: FontWeight.w400,
                color: HomePremiumSurfaces.metaMuted.withOpacity(0.55),
                height: 1.1,
              ),
            ),
          ),
          Expanded(
            child: Text(
              '$time$liveHint',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: timeSize,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.1,
                height: 1.1,
                color: HomePremiumSurfaces.metaMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
