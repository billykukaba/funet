import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/channels/channel_navigation.dart';

/// Liste des Chaînes du propriétaire courant (mock [FunetCurrentUserStore]).
///
/// Chaque carte : « Voir le profil » (public) et « Gérer » (espace propriétaire).
/// Pas de compteur d’abonnés (aucune source fiable encore).
class MyChannelsPage extends StatelessWidget {
  const MyChannelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = LocalFunetChannelRepository.instance;
    final ownerId = FunetCurrentUserStore.instance.user.id;

    return ListenableBuilder(
      listenable: Listenable.merge([
        repo,
        FunetCurrentUserStore.instance,
      ]),
      builder: (context, _) {
        final channels = repo.listByOwner(ownerId);
        return FunetFullscreenScaffold(
          title: 'Mes Chaînes',
          subtitle:
              'Profil public et gestion — identité mock, stockage session.',
          actions: [
            IconButton(
              tooltip: 'Créer une Chaîne',
              onPressed: () async {
                final created = await ChannelNavigation.openCreate(context);
                if (created != null && context.mounted) {
                  ChannelNavigation.openManage(context, created);
                }
              },
              icon: const FunetIcon(FunetSymbols.add),
            ),
          ],
          body: channels.isEmpty
              ? _EmptyChannels(
                  onCreate: () async {
                    final created = await ChannelNavigation.openCreate(context);
                    if (created != null && context.mounted) {
                      ChannelNavigation.openManage(context, created);
                    }
                  },
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: channels.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _ChannelCard(channel: channels[index]);
                  },
                ),
        );
      },
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({required this.channel});

  final FunetChannel channel;

  @override
  Widget build(BuildContext context) {
    final desc = channel.description.trim();
    final shortDesc = desc.isEmpty
        ? null
        : (desc.length > 90 ? '${desc.substring(0, 90)}…' : desc);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      FunetColorRoles.secondaryAction.withValues(alpha: 0.35),
                  backgroundImage: channel.profileImageUrl != null
                      ? NetworkImage(channel.profileImageUrl!)
                      : null,
                  child: channel.profileImageUrl == null
                      ? Text(
                          channel.name.isNotEmpty
                              ? channel.name[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        channel.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FunetTypography.titleMedium(),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          channel.handleDisplay,
                          if (channel.category != null &&
                              channel.category!.isNotEmpty)
                            channel.category!,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FunetTypography.labelMedium(
                          color: FunetColorRoles.secondaryText,
                        ),
                      ),
                      if (shortDesc != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          shortDesc,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FunetTypography.bodyMedium(
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        ChannelNavigation.openProfile(context, channel),
                    child: const Text('Voir le profil'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (!ChannelNavigation.canCurrentUserManage(channel.id)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Vous n’êtes pas autorisé à gérer cette Chaîne.',
                            ),
                          ),
                        );
                        return;
                      }
                      ChannelNavigation.openManage(context, channel);
                    },
                    child: const Text('Gérer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChannels extends StatelessWidget {
  const _EmptyChannels({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(
              FunetSymbols.badge,
              size: 40,
              color: Colors.white.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune Chaîne pour l’instant',
              textAlign: TextAlign.center,
              style: FunetTypography.titleMedium(),
            ),
            const SizedBox(height: 8),
            Text(
              'Une Chaîne FUNET présente une activité ou une marque. '
              'Elle n’est pas votre compte personnel.',
              textAlign: TextAlign.center,
              style: FunetTypography.bodyMedium(
                color: FunetColorRoles.secondaryText,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Créer une Chaîne'),
            ),
          ],
        ),
      ),
    );
  }
}
