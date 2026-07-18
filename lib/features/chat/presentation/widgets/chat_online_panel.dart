import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';

class ChatOnlinePanel extends StatelessWidget {
  const ChatOnlinePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final secure = ChatMockData.secureOnlineContacts();
    final public = ChatMockData.publicOnlineSubscribers();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        const _SectionHeader(
          icon: FunetSymbols.lock,
          title: 'Messagerie sécurisée',
          subtitle: 'Contacts possédant votre numéro de téléphone',
        ),
        if (secure.isEmpty)
          const FunetEmptyState.followers(compact: true)
        else
          ...secure.map((u) => _OnlineContactTile(user: u, secure: true)),
        const SizedBox(height: 20),
        const _SectionHeader(
          icon: FunetSymbols.groups,
          title: 'Messagerie publique',
          subtitle: 'Abonnés (amis) actuellement en ligne',
        ),
        if (public.isEmpty)
          const FunetEmptyState.messages(compact: true)
        else
          ...public.map((u) => _OnlineContactTile(user: u, secure: false)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        child: Row(
          children: [
            FunetIcon(icon, color: FunetColors.cyan),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.65),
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
}

class _OnlineContactTile extends StatelessWidget {
  const _OnlineContactTile({required this.user, required this.secure});

  final UserProfile user;
  final bool secure;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => ConversationPage.open(context, user),
      leading: GestureDetector(
        onTap: () => ProfileNavigation.openUser(context, user),
        child: FunetAvatar(
          imageUrl: user.profilePicture,
          size: FunetAvatarSizes.l,
        ),
      ),
      title: Text(user.displayName),
      subtitle: Text('${user.city}, ${user.country}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: FunetColors.cyan,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          FunetIcon(
            secure ? FunetSymbols.lock : FunetSymbols.publicGlobe,
            size: 18,
            color: FunetColors.cyan.withOpacity(0.9),
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        style: TextStyle(color: Colors.white.withOpacity(0.5)),
      ),
    );
  }
}
