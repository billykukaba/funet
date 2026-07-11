import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/chat/presentation/jarvis_chat_page.dart';
import 'package:funet/core/settings/data/chat_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final users = [...MockData.chatUsers]
      ..sort((a, b) => (b.online ? 1 : 0) - (a.online ? 1 : 0));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.paperplane),
            const SizedBox(width: 8),
            const Text('Chat'),
          ],
        ),
        actions: MediaQuery.sizeOf(context).width >= 380
            ? [
                IconButton(
                  onPressed: () {},
                  tooltip: 'New direct message',
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: () => openChatSettings(context),
                  icon: const Icon(Icons.settings),
                  tooltip: 'Paramètres Chat',
                ),
                IconButton(
                  onPressed: () => FunetInteractions.openSearch(
                    context,
                    scope: FunetSearchScope.chat,
                    hint: 'Rechercher un contact…',
                  ),
                  icon: const Icon(Icons.search),
                ),
              ]
            : [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    switch (value) {
                      case 'new':
                        break;
                      case 'settings':
                        openChatSettings(context);
                      case 'search':
                        FunetInteractions.openSearch(
                          context,
                          scope: FunetSearchScope.chat,
                          hint: 'Rechercher un contact…',
                        );
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'new',
                      child: Text('Nouveau message'),
                    ),
                    PopupMenuItem(
                      value: 'settings',
                      child: Text('Paramètres'),
                    ),
                    PopupMenuItem(
                      value: 'search',
                      child: Text('Rechercher'),
                    ),
                  ],
                ),
              ],
      ),
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.chat,
        child: SafeArea(
          top: false,
          child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: ActionChip(
                  label: const Text('AI Conversational'),
                  onPressed: () => JarvisChatPage.open(context),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(child: Chip(label: Text('Communities'))),
            ],
          ),
          const SizedBox(height: 12),
          const _ActiveCases(),
          const SizedBox(height: 14),
          ...users.map((u) => _ContactTile(user: u)),
        ],
        ),
        ),
      ),
    );
  }
}

class _ActiveCases extends StatelessWidget {
  const _ActiveCases();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: MockData.chatUsers.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final user = MockData.chatUsers[i];
          return SizedBox(
            width: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: () => ConversationPage.open(context, user),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.network(user.coverImage, fit: BoxFit.cover),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          child: Text(
                            user.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: () => ProfileNavigation.openUser(context, user),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(user.profilePicture),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => ConversationPage.open(context, user),
      // Opens conversation immediately with fullscreen transition.
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      leading: GestureDetector(
        onTap: () => ProfileNavigation.openUser(context, user),
        child: Stack(
          children: [
            CircleAvatar(backgroundImage: NetworkImage(user.profilePicture)),
            Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 6,
                backgroundColor: user.online ? Colors.blue : Colors.white,
              ),
            ),
          ],
        ),
      ),
      title: Text(
        user.username,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${user.city}, ${user.country}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('3'),
      ),
    );
  }
}
