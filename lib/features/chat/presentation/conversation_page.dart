import 'package:flutter/material.dart';

import 'package:funet/core/data/chat_mock_data.dart';

import 'package:funet/core/data/mock_data.dart';

import 'package:funet/core/models/chat_message.dart';

import 'package:funet/core/models/user_profile.dart';

import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';

import 'package:funet/core/navigation/funet_fullscreen_route.dart';

import 'package:funet/core/navigation/profile_navigation.dart';

import 'package:funet/core/theme/funet_background_store.dart';

import 'package:funet/core/theme/funet_colors.dart';

import 'package:funet/core/widgets/funet_background_layer.dart';



class ConversationPage extends StatefulWidget {

  const ConversationPage({super.key, required this.user});



  final UserProfile user;



  static void open(BuildContext context, UserProfile user) {

    openFunetFullscreen(

      context,

      ConversationPage(user: user),

    );

  }



  @override

  State<ConversationPage> createState() => _ConversationPageState();

}



class _ConversationPageState extends State<ConversationPage> {

  final _inputController = TextEditingController();

  final _scrollController = ScrollController();

  late List<ChatMessage> _messages;



  @override

  void initState() {

    super.initState();

    ContextEngine.instance.updateContext(
      openConversationId: widget.user.id,
      openConversationUsername: widget.user.username,
    );

    _messages = List.of(ChatMockData.threadFor(widget.user.id));

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

  }



  @override

  void dispose() {

    ContextEngine.instance.updateContext(clearOpenConversation: true);

    _inputController.dispose();

    _scrollController.dispose();

    super.dispose();

  }



  void _scrollToBottom() {

    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(

      _scrollController.position.maxScrollExtent,

      duration: const Duration(milliseconds: 280),

      curve: Curves.easeOutCubic,

    );

  }



  void _sendMessage() {

    final text = _inputController.text.trim();

    if (text.isEmpty) return;



    setState(() {

      _messages.add(

        ChatMessage(

          id: 'local-${DateTime.now().millisecondsSinceEpoch}',

          text: text,

          isMine: true,

          sentAt: DateTime.now(),

        ),

      );

      _inputController.clear();

    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

  }



  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.transparent,

      resizeToAvoidBottomInset: true,

      body: FunetBackgroundLayer(

        scope: FunetBackgroundScope.chat,

        child: SafeArea(
          bottom: false,
          child: Column(

            children: [

              _ConversationTopBar(user: widget.user),

              Expanded(

                child: ListView.builder(

                  controller: _scrollController,

                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),

                  itemCount: _messages.length,

                  itemBuilder: (_, index) {

                    return _MessageBubble(

                      message: _messages[index],

                      peer: widget.user,

                      me: MockData.currentUser,

                    );

                  },

                ),

              ),

              _MessageInputBar(

                controller: _inputController,

                onSend: _sendMessage,

              ),

            ],

          ),

        ),

      ),

    );

  }

}



class _ConversationTopBar extends StatelessWidget {

  const _ConversationTopBar({required this.user});



  final UserProfile user;



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.fromLTRB(4, 6, 8, 10),

      decoration: BoxDecoration(

        border: Border(

          bottom: BorderSide(color: FunetColors.gold.withOpacity(0.12)),

        ),

      ),

      child: Row(

        children: [

          FunetBackIconButton(color: FunetColors.gold),

          GestureDetector(

            onTap: () => ProfileNavigation.openUser(context, user),

            child: CircleAvatar(

              radius: 20,

              backgroundImage: NetworkImage(user.profilePicture),

            ),

          ),

          const SizedBox(width: 10),

          Expanded(

            child: GestureDetector(

              onTap: () => ProfileNavigation.openUser(context, user),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(

                    user.username,

                    maxLines: 1,

                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(

                      fontWeight: FontWeight.w700,

                      fontSize: 16,

                      color: FunetColors.white,

                    ),

                  ),

                  Text(

                    user.online ? 'En ligne' : 'Hors ligne',

                    style: TextStyle(

                      fontSize: 12,

                      color: user.online

                          ? FunetColors.gold.withOpacity(0.95)

                          : Colors.white.withOpacity(0.5),

                    ),

                  ),

                ],

              ),

            ),

          ),

          IconButton(

            onPressed: () {},

            icon: Icon(Icons.call_outlined, color: FunetColors.gold.withOpacity(0.95)),

          ),

          IconButton(

            onPressed: () {},

            icon: Icon(Icons.videocam_outlined, color: FunetColors.gold.withOpacity(0.95)),

          ),

        ],

      ),

    );

  }

}



double _bubbleMaxWidth(BuildContext context) =>

    MediaQuery.sizeOf(context).width * 0.62;



class _MessageBubble extends StatelessWidget {

  const _MessageBubble({

    required this.message,

    required this.peer,

    required this.me,

  });



  final ChatMessage message;

  final UserProfile peer;

  final UserProfile me;



  static const _avatarGap = 8.0;



  @override

  Widget build(BuildContext context) {

    final isMine = message.isMine;

    final maxW = _bubbleMaxWidth(context);

    final profile = isMine ? me : peer;



    final bubble = ConstrainedBox(

      constraints: BoxConstraints(maxWidth: maxW),

      child: _BubbleShell(

        isMine: isMine,

        child: Text(

          message.text,

          style: TextStyle(

            fontSize: 15,

            height: 1.4,

            color: isMine

                ? FunetColors.white.withOpacity(0.96)

                : FunetColors.white.withOpacity(0.9),

          ),

        ),

      ),

    );



    final avatar = _MessageAvatar(

      user: profile,

      isMine: isMine,

    );



    return Padding(

      padding: const EdgeInsets.only(bottom: 12),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.end,

        children: isMine

            ? [

                const Spacer(),

                avatar,

                const SizedBox(width: _avatarGap),

                bubble,

              ]

            : [

                bubble,

                const SizedBox(width: _avatarGap),

                avatar,

                const Spacer(),

              ],

      ),

    );

  }

}



class _MessageAvatar extends StatelessWidget {

  const _MessageAvatar({required this.user, required this.isMine});



  final UserProfile user;

  final bool isMine;



  @override

  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: () => ProfileNavigation.openUser(context, user),

      child: Container(

        decoration: BoxDecoration(

          shape: BoxShape.circle,

          border: Border.all(

            color: isMine

                ? FunetColors.gold.withOpacity(0.55)

                : Colors.white.withOpacity(0.15),

            width: 1.5,

          ),

          boxShadow: [

            BoxShadow(

              color: isMine

                  ? FunetColors.gold.withOpacity(0.2)

                  : Colors.black.withOpacity(0.4),

              blurRadius: 8,

              offset: const Offset(0, 2),

            ),

          ],

        ),

        child: CircleAvatar(

          radius: 16,

          backgroundImage: NetworkImage(user.profilePicture),

        ),

      ),

    );

  }

}



class _BubbleShell extends StatelessWidget {

  const _BubbleShell({required this.isMine, required this.child});



  final bool isMine;

  final Widget child;



  @override

  Widget build(BuildContext context) {

    const radius = 20.0;

    const tail = 6.0;



    return DecoratedBox(

      decoration: BoxDecoration(

        borderRadius: BorderRadius.only(

          topLeft: const Radius.circular(radius),

          topRight: const Radius.circular(radius),

          bottomLeft: Radius.circular(isMine ? radius : tail),

          bottomRight: Radius.circular(isMine ? tail : radius),

        ),

        gradient: LinearGradient(

          colors: isMine

              ? [

                  FunetColors.gold.withOpacity(0.28),

                  const Color(0xFF1A1508),

                ]

              : [

                  const Color(0xFF141418),

                  const Color(0xFF101012),

                ],

          begin: Alignment.topLeft,

          end: Alignment.bottomRight,

        ),

        border: Border.all(

          color: isMine

              ? FunetColors.gold.withOpacity(0.4)

              : Colors.white.withOpacity(0.08),

        ),

        boxShadow: [

          BoxShadow(

            color: isMine

                ? FunetColors.gold.withOpacity(0.12)

                : Colors.black.withOpacity(0.35),

            blurRadius: 12,

            offset: const Offset(0, 4),

          ),

        ],

      ),

      child: Padding(

        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        child: child,

      ),

    );

  }

}



class _MessageInputBar extends StatelessWidget {

  const _MessageInputBar({

    required this.controller,

    required this.onSend,

  });



  final TextEditingController controller;

  final VoidCallback onSend;



  @override

  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),

      decoration: BoxDecoration(

        color: Colors.black.withOpacity(0.35),

        border: Border(

          top: BorderSide(color: FunetColors.gold.withOpacity(0.12)),

        ),

      ),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.end,

        children: [

          Expanded(

            child: Container(

              decoration: BoxDecoration(

                color: Colors.white.withOpacity(0.06),

                borderRadius: BorderRadius.circular(26),

                border: Border.all(

                  color: FunetColors.gold.withOpacity(0.15),

                ),

              ),

              child: Row(

                crossAxisAlignment: CrossAxisAlignment.end,

                children: [

                  IconButton(

                    onPressed: () {},

                    icon: Icon(

                      Icons.add_rounded,

                      color: FunetColors.gold.withOpacity(0.9),

                    ),

                  ),

                  Expanded(

                    child: TextField(

                      controller: controller,

                      style: const TextStyle(color: FunetColors.white, fontSize: 15),

                      minLines: 1,

                      maxLines: 4,

                      textInputAction: TextInputAction.send,

                      onSubmitted: (_) => onSend(),

                      decoration: InputDecoration(

                        hintText: 'Message…',

                        hintStyle: TextStyle(

                          color: Colors.white.withOpacity(0.4),

                        ),

                        border: InputBorder.none,

                        contentPadding: const EdgeInsets.fromLTRB(

                          0,

                          12,

                          4,

                          12,

                        ),

                      ),

                    ),

                  ),

                  IconButton(

                    onPressed: () {},

                    icon: Icon(

                      Icons.mic_none_rounded,

                      color: FunetColors.gold.withOpacity(0.9),

                    ),

                  ),

                ],

              ),

            ),

          ),

          const SizedBox(width: 10),

          GestureDetector(

            onTap: onSend,

            child: Container(

              width: 48,

              height: 48,

              alignment: Alignment.center,

              decoration: BoxDecoration(

                gradient: LinearGradient(

                  begin: Alignment.topLeft,

                  end: Alignment.bottomRight,

                  colors: [

                    FunetColors.gold.withOpacity(0.45),

                    FunetColors.gold.withOpacity(0.2),

                  ],

                ),

                shape: BoxShape.circle,

                border: Border.all(

                  color: FunetColors.gold.withOpacity(0.55),

                ),

                boxShadow: [

                  BoxShadow(

                    color: FunetColors.gold.withOpacity(0.25),

                    blurRadius: 12,

                    offset: const Offset(0, 2),

                  ),

                ],

              ),

              child: const Icon(

                Icons.send_rounded,

                color: FunetColors.goldSoft,

                size: 22,

              ),

            ),

          ),

        ],

      ),

    );

  }

}


