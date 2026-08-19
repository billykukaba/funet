import 'package:flutter/material.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/funet_hero_tags.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/widgets/publications/publication_caption.dart';

/// Auteur + description au-dessus du contenu (jamais dans le média).
class HomeAuthorHeader extends StatefulWidget {
  const HomeAuthorHeader({
    super.key,
    required this.post,
    this.showCaption = true,
  });

  final Publication post;
  final bool showCaption;

  @override
  State<HomeAuthorHeader> createState() => _HomeAuthorHeaderState();
}

class _HomeAuthorHeaderState extends State<HomeAuthorHeader> {
  late bool _following;

  Publication get post => widget.post;

  @override
  void initState() {
    super.initState();
    _syncFollowing();
  }

  @override
  void didUpdateWidget(covariant HomeAuthorHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.authorName != post.authorName) {
      _syncFollowing();
    }
  }

  void _syncFollowing() {
    final me = FunetCurrentUserStore.instance.user;
    final rel = LocalRelationshipRepository.instance.get(me.id, post.authorName);
    _following = rel.isFollowing;
  }

  Future<void> _onFollowChanged(bool next) async {
    final me = FunetCurrentUserStore.instance.user;
    final repo = LocalRelationshipRepository.instance;
    if (next) {
      await repo.follow(me.id, post.authorName);
    } else {
      await repo.unfollow(me.id, post.authorName);
    }
    if (!mounted) return;
    setState(() => _following = next);
  }

  String get _handle {
    final slug = post.authorName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    return '@${slug.isEmpty ? 'funet' : slug.toLowerCase()}';
  }

  String get _relativeTime {
    const options = ['12m', '1h', '2h', '5h', '1j', '2j'];
    return options[post.id.hashCode.abs() % options.length];
  }

  @override
  Widget build(BuildContext context) {
    final me = FunetCurrentUserStore.instance.user;
    final isMe = post.authorName == me.displayName ||
        post.authorName.toLowerCase() == me.username;
    // Bouton toujours présent (sauf soi-même) — ne disparaît jamais après abonnement.
    final showFollow = !isMe;
    final profileUser = ProfileMockData.userForPublication(post);
    final avatarHeroTag = FunetHeroTags.avatar(
      isMe ? me.id : profileUser.id,
      scope: post.id,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        FunetSpacing.xs,
        0,
        FunetSpacing.xs,
        FunetSpacing.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => ProfileNavigation.openPublication(
                    context,
                    post,
                    avatarHeroTag: avatarHeroTag,
                  ),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      FunetAvatar(
                        userId: isMe ? me.id : null,
                        imageUrl:
                            isMe ? me.profilePicture : post.authorAvatar,
                        size: FunetAvatarSizes.m,
                        heroTag: avatarHeroTag,
                      ),
                      const SizedBox(width: FunetSpacing.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.authorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                                letterSpacing: 0.1,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$_handle · $_relativeTime',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w400,
                                color: FunetColorRoles.textMuted
                                    .withOpacity(0.95),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showFollow) ...[
                const SizedBox(width: 8),
                FunetFollowControls(
                  following: _following,
                  confirmUnfollow: true,
                  onFollowChanged: _onFollowChanged,
                ),
              ],
            ],
          ),
          if (widget.showCaption && post.caption.trim().isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.s + 2),
            PublicationCaption(text: post.caption),
          ],
        ],
      ),
    );
  }
}
