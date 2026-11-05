import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/channels/funet_channel_subscription_store.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/core/social/funet_social_relation_kind.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/features/channels/channel_navigation.dart';

/// Profil public d’une Chaîne FUNET — distinct du [UserProfilePage] personnel.
///
/// Abonnement : [FunetSocialRelationKind.channelSubscribe] +
/// [FunetChannelSubscriptionStore] (mémoire session, pas de sync serveur).
class ChannelProfilePage extends StatelessWidget {
  const ChannelProfilePage({super.key, required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context) {
    final repo = LocalFunetChannelRepository.instance;
    final subs = FunetChannelSubscriptionStore.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([
        repo,
        subs,
        FunetCurrentUserStore.instance,
        LocalFunetPublicationStore.instance,
      ]),
      builder: (context, _) {
        final channel = repo.getById(channelId);
        // Profil public : une Chaîne inactive n’est pas exposée comme profil actif
        // (évite de présenter une identité Chaîne hors service).
        final showPublic = channel != null && channel.isActive;
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: FunetBackgroundLayer(
            scope: FunetBackgroundScope.profile,
            child: SafeArea(
              child: showPublic
                  ? _ChannelProfileBody(channel: channel)
                  : _MissingChannel(),
            ),
          ),
        );
      },
    );
  }
}

class _MissingChannel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            onPressed: () => FunetBackNavigation.pop(context),
            icon: const FunetIcon(FunetSymbols.arrowBack),
            tooltip: 'Retour',
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              'Cette Chaîne est introuvable ou inactive.',
              style: FunetTypography.bodyMedium(
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ChannelProfileBody extends StatelessWidget {
  const _ChannelProfileBody({required this.channel});

  final FunetChannel channel;

  @override
  Widget build(BuildContext context) {
    final viewerId = FunetCurrentUserStore.instance.user.id;
    final isOwner = channel.isOwnedBy(viewerId);
    final subscribed = FunetChannelSubscriptionStore.instance.isSubscribed(
      viewerUserId: viewerId,
      channelId: channel.id,
    );
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 480;
    final coverHeight = isNarrow ? 140.0 : 168.0;
    final avatarRadius = isNarrow ? 44.0 : 50.0;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => FunetBackNavigation.pop(context),
                  icon: const FunetIcon(FunetSymbols.arrowBack),
                  tooltip: 'Retour',
                ),
                const Spacer(),
                if (isOwner)
                  TextButton(
                    onPressed: () =>
                        ChannelNavigation.openManage(context, channel),
                    child: const Text('Gérer'),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(isNarrow ? 12 : 14, 4, isNarrow ? 12 : 14, 8),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      height: coverHeight,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            FunetColorRoles.secondaryAction.withValues(alpha: 0.55),
                            Colors.white.withValues(alpha: 0.08),
                          ],
                        ),
                        image: channel.coverImageUrl != null
                            ? DecorationImage(
                                image: NetworkImage(channel.coverImageUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      bottom: -(avatarRadius * 0.55),
                      child: CircleAvatar(
                        radius: avatarRadius + 3,
                        backgroundColor: Colors.black.withValues(alpha: 0.35),
                        child: CircleAvatar(
                          radius: avatarRadius,
                          backgroundColor:
                              FunetColorRoles.secondaryAction.withValues(
                            alpha: 0.4,
                          ),
                          backgroundImage: channel.profileImageUrl != null
                              ? NetworkImage(channel.profileImageUrl!)
                              : null,
                          child: channel.profileImageUrl == null
                              ? Text(
                                  channel.name.isNotEmpty
                                      ? channel.name[0].toUpperCase()
                                      : 'C',
                                  style: TextStyle(
                                    fontSize: avatarRadius * 0.7,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: avatarRadius * 0.7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    'Chaîne FUNET',
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  channel.name,
                  textAlign: TextAlign.center,
                  style: FunetTypography.titleLarge(),
                ),
                const SizedBox(height: 4),
                Text(
                  channel.handleDisplay,
                  style: FunetTypography.labelMedium(
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                if (channel.category != null &&
                    channel.category!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    channel.category!,
                    style: FunetTypography.labelMedium(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ],
                if (channel.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    channel.description,
                    textAlign: TextAlign.center,
                    style: FunetTypography.bodyMedium(),
                  ),
                ],
                const SizedBox(height: 16),
                if (isOwner)
                  Text(
                    'Vous êtes le propriétaire de cette Chaîne.',
                    textAlign: TextAlign.center,
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.secondaryText,
                    ),
                  )
                else
                  FunetFollowControls(
                    following: subscribed,
                    relationKind: FunetSocialRelationKind.channelSubscribe,
                    expanded: true,
                    onFollowChanged: (active) async {
                      final store = FunetChannelSubscriptionStore.instance;
                      if (active) {
                        await store.subscribe(
                          viewerUserId: viewerId,
                          channelId: channel.id,
                        );
                      } else {
                        await store.unsubscribe(
                          viewerUserId: viewerId,
                          channelId: channel.id,
                        );
                      }
                    },
                  ),
                const SizedBox(height: 8),
                if (!isOwner)
                  Text(
                    'Abonnement stocké en mémoire (session) — pas encore sync serveur.',
                    textAlign: TextAlign.center,
                    style: FunetTypography.labelSmall(
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              'Publications',
              style: FunetTypography.titleMedium(),
            ),
          ),
        ),
        _ChannelPublicationsSliver(channelId: channel.id),
      ],
    );
  }
}

/// Liste filtrée par [channelId] — store mémoire session, pas le fil Home.
class _ChannelPublicationsSliver extends StatelessWidget {
  const _ChannelPublicationsSliver({required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context) {
    final pubs =
        LocalFunetPublicationStore.instance.listByChannelId(channelId);

    if (pubs.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          child: Text(
            'Aucune publication de Chaîne pour l’instant.',
            style: FunetTypography.bodyMedium(
              color: FunetColorRoles.secondaryText,
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final post = pubs[index];
            return _ChannelPublicationTile(post: post);
          },
          childCount: pubs.length,
        ),
      ),
    );
  }
}

class _ChannelPublicationTile extends StatelessWidget {
  const _ChannelPublicationTile({required this.post});

  final Publication post;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        key: Key('channel_pub_${post.id}'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: FunetColorRoles.surfaceElevated.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: FunetColorRoles.surfaceSecondary,
                  // Pas de NetworkImage ici : évite les dépendances réseau
                  // pour la liste profil ; l’avatar URL reste sur [post].
                  child: FunetIcon(FunetSymbols.badge, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    post.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FunetTypography.titleMedium(),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.surfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: FunetColorRoles.neutralBorderSubtle,
                    ),
                  ),
                  child: Text(
                    'Chaîne',
                    style: FunetTypography.bodyMedium(
                      color: FunetColorRoles.secondaryText,
                    ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.caption.isEmpty ? '(Sans texte)' : post.caption,
              style: FunetTypography.bodyMedium(),
            ),
          ],
        ),
      ),
    );
  }
}
