import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/funet_publication_identity.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';

/// Auteur + description au-dessus du contenu (jamais dans le média).
///
/// Affiche l’identité réelle : compte personnel ou Chaîne FUNET
/// ([Publication.authorKind] / [Publication.channelId]).
class HomeAuthorHeader extends StatelessWidget {
  const HomeAuthorHeader({
    super.key,
    required this.post,
    this.showCaption = true,
  });

  final Publication post;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    final me = FunetCurrentUserStore.instance.user;
    final isMe = FunetPublicationIdentity.isPersonalCurrentUser(post, me);
    final channelBadge =
        FunetPublicationIdentity.authorKindBadgeLabel(post);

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
          GestureDetector(
            onTap: () => ProfileNavigation.openPublication(context, post),
            child: Row(
              children: [
                FunetAvatar(
                  userId: isMe ? me.id : null,
                  imageUrl: isMe ? me.profilePicture : post.authorAvatar,
                  size: FunetAvatarSizes.m,
                ),
                const SizedBox(width: FunetSpacing.m),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      if (channelBadge != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          channelBadge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showCaption && post.caption.trim().isNotEmpty) ...[
            const SizedBox(height: FunetSpacing.s),
            Text(
              post.caption,
              style: TextStyle(
                color: Colors.white.withOpacity(0.82),
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
