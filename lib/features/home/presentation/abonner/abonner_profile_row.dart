import 'package:flutter/material.dart';
import 'package:funet/core/data/abonner_mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/abonner/abonner_follow_controls.dart';
import 'package:funet/features/home/presentation/abonner/abonner_premium_surfaces.dart';
import 'package:funet/features/home/presentation/theme/home_funet_signature.dart';

/// Ligne profil Découvrir — identité premium, structure inchangée.
///
/// Avatar | nom + meta | [AbonnerFollowControls] (Magnetic Subscribe).
class AbonnerProfileRow extends StatefulWidget {
  const AbonnerProfileRow({
    super.key,
    required this.user,
    required this.isFollowing,
    required this.onFollowChanged,
  });

  final SuggestedUser user;
  final bool isFollowing;
  final ValueChanged<bool> onFollowChanged;

  @override
  State<AbonnerProfileRow> createState() => _AbonnerProfileRowState();
}

class _AbonnerProfileRowState extends State<AbonnerProfileRow> {
  var _hovered = false;

  void _openProfile() {
    ProfileNavigation.openSuggested(context, widget.user);
  }

  String get _meta {
    final u = widget.user;
    if (u.mutualFriends > 0) {
      return '${u.country} · ${u.mutualFriends} amis en commun';
    }
    return u.country;
  }

  @override
  Widget build(BuildContext context) {
    final motion = HomeFunetSignature.interactionDuration(context);
    final curve = HomeFunetSignature.interactionCurve(context);
    final reduce = FunetMotion.reduce(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AbonnerPremiumSurfaces.rowGap),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : motion,
          curve: curve,
          decoration: AbonnerPremiumSurfaces.profileRowDecoration(
            elevated: _hovered,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AbonnerPremiumSurfaces.profileRowPadH,
              vertical: AbonnerPremiumSurfaces.profileRowPadV,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                FunetPressable(
                  onTap: _openProfile,
                  borderRadius: BorderRadius.circular(999),
                  child: Semantics(
                    button: true,
                    label: 'Profil ${widget.user.username}',
                    child: DecoratedBox(
                      decoration:
                          AbonnerPremiumSurfaces.profileAvatarDecoration(),
                      child: FunetAvatar(
                        imageUrl: widget.user.avatarUrl,
                        size: AbonnerPremiumSurfaces.profileAvatarSize,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: AbonnerPremiumSurfaces.profileAvatarGap,
                ),
                Expanded(
                  child: FunetPressable(
                    onTap: _openProfile,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: AbonnerPremiumSurfaces.profileNameSize,
                            letterSpacing: 0.12,
                            height: 1.15,
                            color: AbonnerPremiumSurfaces.titleColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AbonnerPremiumSurfaces.metaMuted,
                            fontSize: AbonnerPremiumSurfaces.profileMetaSize,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.1,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AbonnerFollowControls(
                  following: widget.isFollowing,
                  onFollowChanged: widget.onFollowChanged,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
