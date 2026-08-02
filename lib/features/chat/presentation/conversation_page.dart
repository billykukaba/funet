import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/errors/funet_user_errors.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/platform/funet_permission_messages.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_haptics.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/features/chat/presentation/widgets/chat_date_separator.dart';
import 'package:funet/features/chat/presentation/widgets/chat_typing_indicator.dart';
import 'package:funet/features/chat/presentation/widgets/funet_emoji_panel.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';

/// Conversation messagerie classique (utilisateur ↔ utilisateur).
/// Ne pas confondre avec Jarvis Chat (IA).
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
  final _typing = ChatTypingController();
  final _actions = MessageActionService.instance;
  final _drafts = ChatDraftService.instance;
  late List<FunetChatMessage> _messages;
  String? _replyToId;
  String? _replyPreview;
  String? _animateId;
  var _showScrollDown = false;
  var _searchOpen = false;
  final _searchController = TextEditingController();
  List<String> _searchHits = const [];
  var _searchIndex = 0;
  var _recordingVoice = false;
  DateTime? _recordStarted;

  String get _conversationId => widget.user.id;

  @override
  void initState() {
    super.initState();
    ContextEngine.instance.updateContext(
      openConversationId: widget.user.id,
      openConversationUsername: widget.user.username,
    );
    _messages = ChatMockData.threadFor(widget.user.id)
        .map(FunetChatMessage.fromLegacy)
        .toList();
    final draft = _drafts.get(_conversationId);
    if (draft != null) _inputController.text = draft;
    _inputController.addListener(_persistDraft);
    _scrollController.addListener(_onScroll);
    _typing.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _typing.setParticipants([
        ChatActivityParticipant(displayName: widget.user.displayName),
      ]);
      _scrollToBottom(jump: true);
    });
  }

  void _persistDraft() {
    _drafts.save(_conversationId, _inputController.text);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final nearBottom = pos.maxScrollExtent - pos.pixels < 80;
    final show = !nearBottom;
    if (show != _showScrollDown) {
      setState(() => _showScrollDown = show);
    }
  }

  @override
  void dispose() {
    _persistDraft();
    ContextEngine.instance.updateContext(clearOpenConversation: true);
    _inputController.removeListener(_persistDraft);
    _inputController.dispose();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _typing.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (jump) {
      _scrollController.jumpTo(target);
      return;
    }
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _sendMessage([FunetSmartInputSubmit? submit]) async {
    final text = (submit?.text ?? _inputController.text).trim();
    if (text.isEmpty) return;

    final prepared = await _actions.sendTextMessage(
      conversationId: _conversationId,
      text: text,
      replyToId: _replyToId,
    );
    if (!prepared.ok || !mounted) return;

    FunetHaptics.light();
    final id = 'local-${DateTime.now().millisecondsSinceEpoch}';
    final fromVoice = submit?.fromVoice == true;
    setState(() {
      _messages.add(
        FunetChatMessage(
          id: id,
          text: text,
          isMine: true,
          sentAt: DateTime.now(),
          type: fromVoice ? FunetMessageType.voice : FunetMessageType.text,
          status: FunetMessageStatus.sending,
          fromVoice: fromVoice,
          transcript: fromVoice ? text : null,
          audioDuration: fromVoice
              ? Duration(
                  seconds: text.split(RegExp(r'\s+')).length.clamp(3, 40))
              : Duration.zero,
          replyToId: _replyToId,
          replyPreview: _replyPreview,
          replyAuthor: _replyToId != null ? widget.user.displayName : null,
        ),
      );
      _animateId = id;
      _replyToId = null;
      _replyPreview = null;
      _inputController.clear();
      _drafts.clear(_conversationId);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        final i = _messages.indexWhere((m) => m.id == id);
        if (i >= 0) _messages[i].status = FunetMessageStatus.sent;
        _animateId = null;
      });
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          final i = _messages.indexWhere((m) => m.id == id);
          if (i >= 0) _messages[i].status = FunetMessageStatus.delivered;
        });
      });
    });
  }

  Future<void> _startVoiceMessage() async {
    final r =
        await _actions.startVoiceRecording(conversationId: _conversationId);
    if (!r.ok || !mounted) return;
    FunetHaptics.medium();
    setState(() {
      _recordingVoice = true;
      _recordStarted = DateTime.now();
    });
  }

  Future<void> _finishVoiceMessage({required bool send}) async {
    if (!_recordingVoice) return;
    final started = _recordStarted ?? DateTime.now();
    final dur = DateTime.now().difference(started);
    setState(() {
      _recordingVoice = false;
      _recordStarted = null;
    });
    if (!send) {
      await _actions.cancelVoiceRecording(conversationId: _conversationId);
      return;
    }
    await _actions.stopVoiceRecording(conversationId: _conversationId);
    final result = await _actions.sendVoiceMessage(
      conversationId: _conversationId,
      duration: dur,
    );
    if (!mounted) return;
    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      return;
    }
    final id = 'voice-${DateTime.now().millisecondsSinceEpoch}';
    setState(() {
      _messages.add(
        FunetChatMessage(
          id: id,
          text: 'Message vocal',
          isMine: true,
          sentAt: DateTime.now(),
          type: FunetMessageType.voice,
          status: FunetMessageStatus.sent,
          fromVoice: true,
          transcript: 'Message vocal',
          audioDuration: dur,
        ),
      );
      _animateId = id;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _pickMedia() async {
    await _actions.openGallery(conversationId: _conversationId);
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.media,
      );
      if (result == null || result.files.isEmpty || !mounted) return;

      for (final f in result.files) {
        final size = f.size;
        final name = f.name;
        final mime =
            name.toLowerCase().endsWith('.mp4') ? 'video/mp4' : 'image/jpeg';
        final gate = await LocalIntegrityRepository.instance.validateUpload(
          mimeType: mime,
          sizeBytes: size,
          fileName: name,
        );
        if (!gate.accepted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(gate.reason ?? FunetUserErrors.formatRejected),
            ),
          );
          continue;
        }
        final send = await _actions.sendMedia(
          conversationId: _conversationId,
          sizeBytes: size,
          mimeType: mime,
        );
        if (!send.ok) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(send.message)),
          );
          continue;
        }
        final id = 'media-${DateTime.now().millisecondsSinceEpoch}-$name';
        setState(() {
          _messages.add(
            FunetChatMessage(
              id: id,
              text: name,
              isMine: true,
              sentAt: DateTime.now(),
              type: mime.startsWith('video')
                  ? FunetMessageType.video
                  : FunetMessageType.image,
              status: FunetMessageStatus.sent,
            ),
          );
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {
      if (!mounted) return;
      FunetPermissionMessages.showDenied(
        context,
        FunetPermissionMessages.galleryDenied,
      );
    }
  }

  Future<void> _openEmoji() async {
    await _actions.openEmojiPanel(conversationId: _conversationId);
    if (!mounted) return;
    await FunetEmojiPanel.show(
      context,
      onSelect: (emoji) {
        final t = _inputController;
        final sel = t.selection;
        final start = sel.isValid ? sel.start : t.text.length;
        final end = sel.isValid ? sel.end : t.text.length;
        final next = t.text.replaceRange(start, end, emoji);
        t.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: start + emoji.length),
        );
      },
    );
  }

  Future<void> _runSearch(String q) async {
    final r = await _actions.searchMessages(messages: _messages, query: q);
    if (!mounted) return;
    final ids = (r.payload['ids'] as List?)?.cast<String>() ?? const [];
    setState(() {
      _searchHits = ids;
      _searchIndex = 0;
    });
  }

  Future<void> _onLongPress(FunetChatMessage message) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: FunetIcon(
                FunetSymbols.mood,
                color: FunetSemanticIconColors.emoji,
              ),
              title: const Text('Réagir'),
              onTap: () => Navigator.pop(ctx, 'react'),
            ),
            ListTile(
              leading: FunetIcon(
                FunetSymbols.forum,
                color: FunetSemanticIconColors.comment,
              ),
              title: const Text('Répondre'),
              onTap: () => Navigator.pop(ctx, 'reply'),
            ),
            ListTile(
              leading: FunetIcon(
                FunetSymbols.history,
                color: FunetSemanticIconColors.inactive,
              ),
              title: const Text('Copier'),
              onTap: () => Navigator.pop(ctx, 'copy'),
            ),
            ListTile(
              leading: FunetIcon(
                FunetSymbols.share,
                color: FunetSemanticIconColors.share,
              ),
              title: const Text('Transférer'),
              onTap: () => Navigator.pop(ctx, 'forward'),
            ),
            if (message.isMine)
              ListTile(
                leading: const FunetIcon(FunetSymbols.edit),
                title: const Text('Modifier'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            ListTile(
              leading: FunetIcon(
                FunetSymbols.close,
                color: FunetSemanticIconColors.delete,
              ),
              title: const Text('Supprimer pour moi'),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            if (message.isMine)
              ListTile(
                leading: FunetIcon(
                  FunetSymbols.close,
                  color: FunetSemanticIconColors.error,
                ),
                title: const Text('Supprimer pour tout le monde'),
                onTap: () => Navigator.pop(ctx, 'delete_all'),
              ),
            if (!message.isMine)
              ListTile(
                leading: FunetIcon(
                  FunetSymbols.shield,
                  color: FunetSemanticIconColors.warning,
                ),
                title: const Text('Signaler'),
                onTap: () => Navigator.pop(ctx, 'report'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'react':
        final emoji = await showFunetMessageReactionBar(context);
        if (emoji != null && emoji != 'plus' && mounted) {
          await _actions.reactToMessage(
            messageId: message.id,
            emoji: emoji,
            active: true,
          );
          FunetHaptics.light();
          setState(() {
            final map = Map<String, int>.from(message.reactions);
            map[emoji] = (map[emoji] ?? 0) + 1;
            message.reactions = map;
          });
        }
      case 'reply':
        setState(() {
          _replyToId = message.id;
          _replyPreview = message.text;
        });
      case 'copy':
        await Clipboard.setData(ClipboardData(text: message.text));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Copié')),
          );
        }
      case 'forward':
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transfert prêt (sélection à venir)')),
          );
        }
      case 'edit':
        final r = await _actions.editMessage(
          message: message,
          newText: message.text,
          isOwner: message.isMine,
        );
        if (r.ok) {
          setState(() => _inputController.text = message.text);
        }
      case 'delete':
        await _actions.deleteMessage(
          message: message,
          isOwner: message.isMine,
          forEveryone: false,
        );
        setState(() => message.isDeleted = true);
      case 'delete_all':
        final need = await _actions.deleteMessage(
          message: message,
          isOwner: message.isMine,
          forEveryone: true,
        );
        if (need.kind == MessageActionResultKind.needsConfirmation && mounted) {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Supprimer pour tout le monde ?'),
              content: const Text('Cette action est définitive.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Supprimer'),
                ),
              ],
            ),
          );
          if (ok == true) {
            setState(() => message.isDeleted = true);
          }
        }
      case 'report':
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Signalement enregistré')),
          );
        }
    }
  }

  List<Widget> _buildMessageSlivers() {
    final widgets = <Widget>[];
    DateTime? lastDay;
    final groups = groupMessagesVisually(_messages);
    for (final group in groups) {
      final day = group.messages.first.sentAt;
      final dayKey = DateTime(day.year, day.month, day.day);
      if (lastDay == null || lastDay != dayKey) {
        widgets.add(
          FunetChatDateSeparator(label: FunetChatDateSeparator.labelFor(day)),
        );
        lastDay = dayKey;
      }
      for (var i = 0; i < group.messages.length; i++) {
        final m = group.messages[i];
        final highlight =
            _searchHits.isNotEmpty && m.id == _searchHits[_searchIndex];
        final isLastInGroup = i == group.messages.length - 1;
        widgets.add(
          Padding(
            padding: EdgeInsets.only(bottom: isLastInGroup ? 10 : 1),
            child: FunetSendAppear(
              animate: m.id == _animateId,
              child: ColoredBox(
                color: highlight
                    ? FunetColorRoles.activeNavFill.withOpacity(0.35)
                    : Colors.transparent,
                child: FunetFlowBubble(
                  message: m,
                  showTail: isLastInGroup,
                  showTime: isLastInGroup,
                  showAvatar: !m.isMine && isLastInGroup,
                  showSenderName:
                      !m.isMine && i == 0, // nom au-dessus 1ʳᵉ bulle du groupe
                  senderName: widget.user.displayName,
                  senderAvatarUrl: widget.user.profilePicture,
                  onAvatarTap: () =>
                      ProfileNavigation.openUser(context, widget.user),
                  onLongPress: () => _onLongPress(m),
                  onRetry: () {
                    setState(() => m.status = FunetMessageStatus.sending);
                  },
                ),
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.chat,
        conversationId: widget.user.id,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _ConversationTopBar(
                user: widget.user,
                onSearch: () => setState(() => _searchOpen = !_searchOpen),
              ),
              if (_searchOpen)
                Material(
                  color: FunetColorRoles.neutralSurface,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Rechercher dans la conversation…',
                              isDense: true,
                            ),
                            onChanged: _runSearch,
                          ),
                        ),
                        if (_searchHits.isNotEmpty) ...[
                          Text(
                            '${_searchIndex + 1}/${_searchHits.length}',
                            style: TextStyle(
                              color: FunetColorRoles.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Précédent',
                            onPressed: () => setState(() {
                              _searchIndex =
                                  (_searchIndex - 1 + _searchHits.length) %
                                      _searchHits.length;
                            }),
                            icon: const Icon(Icons.keyboard_arrow_up),
                          ),
                          IconButton(
                            tooltip: 'Suivant',
                            onPressed: () => setState(() {
                              _searchIndex =
                                  (_searchIndex + 1) % _searchHits.length;
                            }),
                            icon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    ListView(
                      controller: _scrollController,
                      padding: EdgeInsets.fromLTRB(
                        MediaQuery.sizeOf(context).width < 400 ? 12 : 16,
                        10,
                        MediaQuery.sizeOf(context).width < 400 ? 12 : 16,
                        24,
                      ),
                      children: _buildMessageSlivers(),
                    ),
                    if (_showScrollDown)
                      Positioned(
                        right: 16,
                        bottom: 12,
                        child: FunetScrollToBottomButton(
                          onPressed: () => _scrollToBottom(),
                        ),
                      ),
                  ],
                ),
              ),
              if (_replyPreview != null)
                Material(
                  color: FunetColorRoles.neutralSurface,
                  child: ListTile(
                    dense: true,
                    leading: FunetIcon(
                      FunetSymbols.forum,
                      color: FunetSemanticIconColors.comment,
                    ),
                    title: Text(
                      'Réponse à ${widget.user.displayName}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      _replyPreview!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Annuler',
                      onPressed: () => setState(() {
                        _replyToId = null;
                        _replyPreview = null;
                      }),
                      icon: const FunetIcon(FunetSymbols.close),
                    ),
                  ),
                ),
              if (_recordingVoice)
                Material(
                  color: FunetColorRoles.neutralSurfaceStrong,
                  child: ListTile(
                    leading: FunetIcon(
                      FunetSymbols.mic,
                      color: FunetSemanticIconColors.recording,
                    ),
                    title: const Text('Enregistrement vocal…'),
                    subtitle:
                        const Text('Glisser pour annuler · Micro messagerie'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Annuler',
                          onPressed: () => _finishVoiceMessage(send: false),
                          icon: FunetIcon(
                            FunetSymbols.close,
                            color: FunetSemanticIconColors.delete,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Envoyer',
                          onPressed: () => _finishVoiceMessage(send: true),
                          icon: FunetIcon(
                            FunetSymbols.send,
                            color: FunetSemanticIconColors.send,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: ChatTypingIndicator(
                  participants: _typing.participants,
                ),
              ),
              _MessageInputBar(
                controller: _inputController,
                onSend: _sendMessage,
                onEmoji: _openEmoji,
                onGallery: _pickMedia,
                onVoiceMessage: _startVoiceMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationTopBar extends StatelessWidget {
  const _ConversationTopBar({
    required this.user,
    required this.onSearch,
  });

  final UserProfile user;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;
    final density = compact ? VisualDensity.compact : VisualDensity.standard;

    Widget action({
      required String tooltip,
      required VoidCallback onPressed,
      required Widget icon,
    }) {
      return IconButton(
        tooltip: tooltip,
        visualDensity: density,
        constraints:
            compact ? const BoxConstraints(minWidth: 40, minHeight: 40) : null,
        onPressed: onPressed,
        icon: icon,
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(compact ? 2 : 4, 6, compact ? 4 : 8, 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: FunetColorRoles.neutralBorderSubtle),
        ),
      ),
      child: Row(
        children: [
          const FunetBackIconButton(color: FunetColorRoles.neutralIcon),
          GestureDetector(
            onTap: () => ProfileNavigation.openUser(context, user),
            child: CircleAvatar(
              radius: compact ? 16 : 20,
              backgroundImage: NetworkImage(user.profilePicture),
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: GestureDetector(
              onTap: () => ProfileNavigation.openUser(context, user),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 15 : 16,
                      color: FunetColors.white,
                    ),
                  ),
                  Text(
                    user.online ? 'En ligne' : 'Vu récemment',
                    style: TextStyle(
                      fontSize: 12,
                      color: user.online
                          ? FunetSemanticIconColors.online
                          : FunetColorRoles.tertiaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          action(
            tooltip: 'Rechercher',
            onPressed: onSearch,
            icon: FunetIcon(
              FunetSymbols.search,
              color: FunetSemanticIconColors.inactive,
            ),
          ),
          if (!compact)
            action(
              tooltip: 'Fond de conversation',
              onPressed: () => BackgroundCustomizationPage.open(
                context,
                scope: FunetBackgroundScope.chat,
              ),
              icon: FunetIcon(
                FunetSymbols.wallpaper,
                color: FunetSemanticIconColors.inactive,
              ),
            ),
          action(
            tooltip: 'Appel vocal',
            onPressed: () => FusionCallPage.open(
              context,
              mode: FusionMode.vocal,
              participants: [
                MockData.currentUser.displayName,
                user.displayName,
              ],
            ),
            icon: FunetIcon(
              FunetSymbols.call,
              color: FunetSemanticIconColors.callAudio,
            ),
          ),
          if (!compact)
            action(
              tooltip: 'Appel vidéo',
              onPressed: () => FusionCallPage.open(
                context,
                mode: FusionMode.video,
                participants: [
                  MockData.currentUser.displayName,
                  user.displayName,
                ],
              ),
              icon: FunetIcon(
                FunetSymbols.videocam,
                color: FunetSemanticIconColors.callVideo,
              ),
            ),
          if (compact)
            PopupMenuButton<String>(
              tooltip: 'Plus',
              icon: FunetIcon(
                FunetSymbols.moreVert,
                color: FunetSemanticIconColors.inactive,
              ),
              onSelected: (value) {
                switch (value) {
                  case 'wallpaper':
                    BackgroundCustomizationPage.open(
                      context,
                      scope: FunetBackgroundScope.chat,
                    );
                  case 'video':
                    FusionCallPage.open(
                      context,
                      mode: FusionMode.video,
                      participants: [
                        MockData.currentUser.displayName,
                        user.displayName,
                      ],
                    );
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'wallpaper',
                  child: Text('Fond de conversation'),
                ),
                PopupMenuItem(
                  value: 'video',
                  child: Text('Appel vidéo'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Disposition : [ Message… ] [Emoji] [Galerie] [Micro/Envoyer] — sans « + ».
class _MessageInputBar extends StatelessWidget {
  const _MessageInputBar({
    required this.controller,
    required this.onSend,
    required this.onEmoji,
    required this.onGallery,
    required this.onVoiceMessage,
  });

  final TextEditingController controller;
  final ValueChanged<FunetSmartInputSubmit> onSend;
  final VoidCallback onEmoji;
  final VoidCallback onGallery;
  final VoidCallback onVoiceMessage;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, 10, 10 + bottomInset.clamp(4, 24)),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        border: Border(
          top: BorderSide(color: FunetColorRoles.neutralBorderSubtle),
        ),
      ),
      child: FunetSmartInput(
        mode: FunetSmartInputMode.message,
        controller: controller,
        hintText: 'Message…',
        maxLines: 4,
        fillColor: FunetColorRoles.neutralSurface,
        enterToSend: true,
        enableVoice: false,
        onEmptyAction: onVoiceMessage,
        trailingBeforeAction: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Emoji',
              onPressed: onEmoji,
              icon: FunetIcon(
                FunetSymbols.mood,
                color: FunetSemanticIconColors.emoji,
              ),
            ),
            IconButton(
              tooltip: 'Galerie',
              onPressed: onGallery,
              icon: FunetIcon(
                FunetSymbols.image,
                color: FunetSemanticIconColors.gallery,
              ),
            ),
          ],
        ),
        onSubmit: onSend,
      ),
    );
  }
}
