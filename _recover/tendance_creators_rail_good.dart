import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';

/// Rail horizontal de cartes créateurs — même composant que la page Tendance.
///
/// Réutilisé par Tendance (fullscreen) et Home (bloc recommandation).
class TendanceCreatorsRail extends StatefulWidget {
  const TendanceCreatorsRail({
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
    this.initialFollowed,
    this.onToggleFollow,
  });

  /// Padding du ListView (Tendance : horizontal L ; Home : souvent zéro).
  final EdgeInsetsGeometry padding;

  /// État initial optionnel (ex. session Tendance).
  final Set<String>? initialFollowed;

  /// Si fourni, le parent contrôle le follow ; sinon état local.
  final ValueChanged<String>? onToggleFollow;

  @override
  State<TendanceCreatorsRail> createState() => _TendanceCreatorsRailState();
}

class _TendanceCreatorsRailState extends State<TendanceCreatorsRail> {
  late Set<String> _followed;

  @override
  void initState() {
    super.initState();
    _followed = {...?widget.initialFollowed};
  }

  @override
  void didUpdateWidget(covariant TendanceCreatorsRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFollowed != null &&
        widget.initialFollowed != oldWidget.initialFollowed) {
      _followed = {...widget.initialFollowed!};
    }
  }

  Set<String> get _effectiveFollowed =>
      widget.initialFollowed ?? _followed;

  void _toggle(String username) {
    final external = widget.onToggleFollow;
    if (external != null) {
      external(username);
      return;
    }
    setState(() {
      if (_followed.contains(username)) {
        _followed.remove(username);
      } else {
        _followed.add(username);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final followed = _effectiveFollowed;
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        itemCount: TendanceMockData.creators.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final c = TendanceMockData.creators[i];
          final isFollowing = followed.contains(c.username);
          return TendanceCreatorProgressCard(
            creator: c,
            isFollowing: isFollowing,
            onFollowChanged: (follow) {
              if (follow != isFollowing) _toggle(c.username);
            },
          );
        },
      ),
    );
  }
}

/// Carte créateur Tendance (design officiel du rail « Créateurs en progression »).
class TendanceCreatorProgressCard extends StatelessWidget {
  const TendanceCreatorProgressCard({
    super.key,
    required this.creator,
    required this.isFollowing,
    required this.onFollowChanged,
  });

  final TendanceCreatorCard creator;
  final bool isFollowing;
  final ValueChanged<bool> onFollowChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurface,
        borderRadius: FunetRadius.cardBorder,
        border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FunetAvatar(imageUrl: creator.avatarUrl, size: FunetAvatarSizes.l),
          const SizedBox(height: 8),
          Text(
            creator.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            '@${creator.username}',
            style: TextStyle(
              fontSize: 12,
              color: FunetColorRoles.secondaryText,
            ),
          ),
          Text(
            '${creator.domain} · ${creator.growthLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
          const Spacer(),
          FunetFollowControls(
            following: isFollowing,
            onFollowChanged: onFollowChanged,
            compact: true,
          ),
        ],
      ),
    );
  }
}
