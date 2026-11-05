import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/features/channels/channel_navigation.dart';

/// Espace de gestion minimal — distinct du [ChannelProfilePage] public.
///
/// Propriété vérifiée via [FunetChannel.isOwnedBy] + identité
/// [FunetCurrentUserStore] (mock session). Stockage Chaînes = mémoire.
class ManageChannelPage extends StatelessWidget {
  const ManageChannelPage({super.key, required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context) {
    final repo = LocalFunetChannelRepository.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([
        repo,
        FunetCurrentUserStore.instance,
      ]),
      builder: (context, _) {
        final channel = repo.getById(channelId);
        final actorId = FunetCurrentUserStore.instance.user.id;

        if (channel == null) {
          return FunetFullscreenScaffold(
            title: 'Gérer la Chaîne',
            body: Center(
              child: Text(
                'Cette Chaîne est introuvable.',
                style: FunetTypography.bodyMedium(
                  color: FunetColorRoles.secondaryText,
                ),
              ),
            ),
          );
        }

        if (!channel.isOwnedBy(actorId)) {
          return FunetFullscreenScaffold(
            title: 'Gérer la Chaîne',
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'Vous n’êtes pas autorisé à gérer cette Chaîne. '
                  'Seuls les propriétaires peuvent accéder à cet espace '
                  '(identité mock locale — pas de sync serveur).',
                  textAlign: TextAlign.center,
                  style: FunetTypography.bodyMedium(
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
              ),
            ),
          );
        }

        return _ManageBody(channel: channel);
      },
    );
  }
}

class _ManageBody extends StatelessWidget {
  const _ManageBody({required this.channel});

  final FunetChannel channel;

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: 'Gérer la Chaîne',
      subtitle: channel.handleDisplay,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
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
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(channel.name, style: FunetTypography.titleMedium()),
                    const SizedBox(height: 2),
                    Text(
                      channel.handleDisplay,
                      style: FunetTypography.labelMedium(
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                    if (channel.category != null &&
                        channel.category!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        channel.category!,
                        style: FunetTypography.labelSmall(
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
          Text(
            'Espace propriétaire — distinct du profil public et du compte '
            'personnel. Les données restent en mémoire de session. '
            'Aucune suppression de Chaîne n’est proposée pour l’instant.',
            style: FunetTypography.labelSmall(
              color: FunetColorRoles.secondaryText,
            ),
          ),
          if (!channel.isActive) ...[
            const SizedBox(height: 12),
            Text(
              'Cette Chaîne est inactive : elle n’apparaît plus en profil '
              'public et ne peut pas servir d’identité de publication.',
              style: FunetTypography.labelSmall(
                color: FunetColorRoles.warningState,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.tonal(
            onPressed: channel.isActive
                ? () => ChannelNavigation.openProfile(context, channel)
                : null,
            child: const Text('Voir le profil public'),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => ChannelNavigation.openEdit(context, channel),
            child: const Text('Modifier les informations'),
          ),
        ],
      ),
    );
  }
}
