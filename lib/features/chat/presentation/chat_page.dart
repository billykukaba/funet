import 'package:flutter/material.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/chat_settings_data.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/features/chat/chat_ui_bridge.dart';
import 'package:funet/features/chat/presentation/widgets/chat_messages_panel.dart';
import 'package:funet/features/chat/presentation/widgets/chat_online_presence_strip.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ChatBridgeWiring.attach(context);
  }

  @override
  void dispose() {
    ChatBridgeWiring.detach();
    super.dispose();
  }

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
        toolbarHeight: 52,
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
      body: const FunetBackgroundLayer(
        scope: FunetBackgroundScope.chat,
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChatOnlinePresenceStrip(),
              Expanded(child: ChatMessagesPanel()),
            ],
          ),
        ),
      ),
    );
  }
}
