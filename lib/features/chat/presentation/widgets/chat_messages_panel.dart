import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/chat/presentation/jarvis_chat_page.dart';
import 'package:funet/core/models/user_profile.dart';

enum ChatListFilter { all, unread, friends, groups, jarvis, archived }

/// Liste Chat — conversations acceptées uniquement (pas d’invitations).
class ChatMessagesPanel extends StatefulWidget {
  const ChatMessagesPanel({super.key});

  @override
  State<ChatMessagesPanel> createState() => _ChatMessagesPanelState();
}

class _ChatMessagesPanelState extends State<ChatMessagesPanel> {
  var _filter = ChatListFilter.all;
  final _extra = LocalConversationRepository.instance;

  @override
  Widget build(BuildContext context) {
    final base = ChatMockData.sortedConversations();
    final acceptedExtra = _extra.acceptedConversations();
    final matchedBase =
        base.where((p) => _matches(p.unreadCount, isFriend: true)).toList();
    final showExtra = _filter == ChatListFilter.all ||
        _filter == ChatListFilter.friends ||
        _filter == ChatListFilter.unread;
    final matchedExtra = showExtra
        ? acceptedExtra
            .where((c) => _matches(c.unreadCount, isFriend: true))
            .toList()
        : const <FunetConversation>[];
    final empty = matchedBase.isEmpty &&
        matchedExtra.isEmpty &&
        _filter != ChatListFilter.jarvis;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Row(
            children: [
              for (final f in ChatListFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(_label(f)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        if (_filter == ChatListFilter.jarvis)
          ListTile(
            leading: const FunetIcon(FunetSymbols.autoAwesome),
            title: const Text('Jarvis'),
            subtitle: const Text('Assistant FUNET'),
            onTap: () => JarvisChatPage.open(context),
          ),
        Expanded(
          child: empty
              ? const FunetEmptyState.messages(compact: true)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  children: [
                    for (final preview in matchedBase)
                      _ConversationTile(preview: preview),
                    for (final c in matchedExtra)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(c.peerAvatar),
                        ),
                        title: Text(c.peerName),
                        subtitle: Text(c.lastMessage),
                        trailing: c.unreadCount > 0
                            ? CircleAvatar(
                                radius: 10,
                                backgroundColor: FunetColorRoles.unreadDot,
                                child: Text(
                                  '${c.unreadCount}',
                                  style: const TextStyle(fontSize: 10),
                                ),
                              )
                            : null,
                        onTap: () => ConversationPage.open(
                          context,
                          UserProfile(
                            id: c.peerId,
                            username: c.peerName,
                            bio: '',
                            profilePicture: c.peerAvatar,
                            coverImage: c.peerAvatar,
                            followersCount: 0,
                            likesCount: 0,
                            country: '',
                            city: '',
                            online: false,
                            messagingPrivacy: MessagingPrivacy.public,
                            achievements: const [],
                            subscriptionType: SubscriptionType.free,
                            createdAt: DateTime.now(),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Les invitations non acceptées n’apparaissent jamais ici. '
                        'Voir Home → S’abonner → Invitations.',
                        style: TextStyle(
                          fontSize: 11,
                          color: FunetColorRoles.tertiaryText,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  bool _matches(int unread, {required bool isFriend}) {
    switch (_filter) {
      case ChatListFilter.all:
      case ChatListFilter.friends:
        return true;
      case ChatListFilter.unread:
        return unread > 0;
      case ChatListFilter.groups:
      case ChatListFilter.archived:
      case ChatListFilter.jarvis:
        return false;
    }
  }

  String _label(ChatListFilter f) {
    switch (f) {
      case ChatListFilter.all:
        return 'Toutes';
      case ChatListFilter.unread:
        return 'Non lues';
      case ChatListFilter.friends:
        return 'Amis';
      case ChatListFilter.groups:
        return 'Groupes';
      case ChatListFilter.jarvis:
        return 'Jarvis';
      case ChatListFilter.archived:
        return 'Archivées';
    }
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.preview});

  final ChatConversationPreview preview;

  @override
  Widget build(BuildContext context) {
    final user = preview.user;
    final timeLabel = _formatTime(preview.lastMessageAt);

    return ListTile(
      onTap: () => ConversationPage.open(context, user),
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: GestureDetector(
        onTap: () => ProfileNavigation.openUser(context, user),
        child: Stack(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(user.profilePicture)),
            if (user.online)
              const Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 6,
                  backgroundColor: FunetColorRoles.onlineState,
                ),
              ),
          ],
        ),
      ),
      title: Text(
        user.displayName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        preview.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            timeLabel,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
          if (preview.unreadCount > 0) ...[
            const SizedBox(height: 4),
            CircleAvatar(
              radius: 10,
              backgroundColor: FunetColorRoles.unreadDot,
              child: Text(
                '${preview.unreadCount}',
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    if (now.difference(t).inDays == 0) {
      return '${t.hour.toString().padLeft(2, '0')}:'
          '${t.minute.toString().padLeft(2, '0')}';
    }
    return '${t.day}/${t.month}';
  }
}
