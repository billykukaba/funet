import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';

/// Panneau En ligne — un seul mode de messagerie actif à la fois.
class ChatOnlinePanel extends StatefulWidget {
  const ChatOnlinePanel({super.key});

  @override
  State<ChatOnlinePanel> createState() => _ChatOnlinePanelState();
}

class _ChatOnlinePanelState extends State<ChatOnlinePanel> {
  MessagingPrivacyMode get _mode => LocalMessagingSettingsRepository.instance
      .get(MockData.currentUser.id)
      .mode;

  Future<void> _changeMode() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FunetMessagingModePage()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final secureMode = _mode == MessagingPrivacyMode.secure;
    final contacts = secureMode
        ? ChatMockData.secureOnlineContacts()
        : ChatMockData.publicOnlineSubscribers();

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        GlassCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: FunetIcon(
              secureMode ? FunetSymbols.lock : FunetSymbols.publicGlobe,
              color: FunetColorRoles.neutralIcon,
            ),
            title: Text(
              secureMode ? 'Messagerie sécurisée' : 'Messagerie publique',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              secureMode
                  ? 'Un seul mode actif. La messagerie publique est désactivée.'
                  : 'Un seul mode actif. La messagerie sécurisée est désactivée.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.65),
              ),
            ),
            trailing: TextButton(
              onPressed: _changeMode,
              child: const Text('Changer'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (contacts.isEmpty)
          const FunetEmptyState.online(compact: true)
        else
          ...contacts.map(
            (u) => _OnlineContactTile(user: u, secure: secureMode),
          ),
      ],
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
              color: FunetColorRoles.onlineState,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          FunetIcon(
            secure ? FunetSymbols.lock : FunetSymbols.publicGlobe,
            size: 18,
            color: FunetColorRoles.neutralIcon,
          ),
        ],
      ),
    );
  }
}
