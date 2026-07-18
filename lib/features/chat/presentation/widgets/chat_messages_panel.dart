import 'package:flutter/material.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';

class ChatMessagesPanel extends StatelessWidget {
  const ChatMessagesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final conversations = ChatMockData.sortedConversations();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      itemCount: conversations.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: Colors.white.withOpacity(0.06),
      ),
      itemBuilder: (_, index) {
        final preview = conversations[index];
        return _ConversationTile(preview: preview);
      },
    );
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
                  backgroundColor: FunetColors.cyan,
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${preview.unreadCount}'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} h';
    return '${diff.inDays} j';
  }
}
