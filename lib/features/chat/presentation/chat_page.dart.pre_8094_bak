import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/chat_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/features/chat/presentation/jarvis_chat_page.dart';
import 'package:funet/features/chat/presentation/widgets/chat_messages_panel.dart';
import 'package:funet/features/chat/presentation/widgets/chat_online_panel.dart';
import 'package:funet/features/chat/presentation/widgets/chat_sub_feature_bar.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  ChatSubFeature _active = ChatSubFeature.messages;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: const FunetBackButton(),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(FunetSymbols.chat),
            SizedBox(width: 8),
            Text('Chat'),
          ],
        ),
        actions: MediaQuery.sizeOf(context).width >= 380
            ? [
                IconButton(
                  onPressed: () {},
                  tooltip: 'New direct message',
                  icon: const FunetIcon(FunetSymbols.edit),
                ),
                IconButton(
                  onPressed: () => openChatSettings(context),
                  icon: const FunetIcon(FunetSymbols.settings),
                  tooltip: 'Paramètres Chat',
                ),
                IconButton(
                  onPressed: () => FunetInteractions.openSearch(
                    context,
                    scope: FunetSearchScope.chat,
                    hint: 'Rechercher un contact…',
                  ),
                  icon: const FunetIcon(FunetSymbols.search),
                ),
              ]
            : [
                PopupMenuButton<String>(
                  icon: const FunetIcon(FunetSymbols.moreVert),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChatSubFeatureBar(
                active: _active,
                onChanged: (feature) => setState(() => _active = feature),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: switch (_active) {
                    ChatSubFeature.messages => const ChatMessagesPanel(
                        key: ValueKey('chat-messages'),
                      ),
                    ChatSubFeature.enLigne => const ChatOnlinePanel(
                        key: ValueKey('chat-online'),
                      ),
                    ChatSubFeature.iaConversationnelle => const JarvisChatPage(
                        key: ValueKey('chat-ia'),
                        embedded: true,
                      ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
