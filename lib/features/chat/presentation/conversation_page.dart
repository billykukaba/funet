import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/errors/funet_user_errors.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/omni/context_engine.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/platform/funet_permission_messages.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_haptics.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/features/chat/presentation/widgets/chat_date_separator.dart';
import 'package:funet/features/chat/presentation/widgets/chat_typing_indicator.dart';
import 'package:funet/features/chat/presentation/widgets/funet_conversation_header.dart';
import 'package:funet/features/chat/presentation/widgets/funet_emoji_panel.dart';
import 'package:funet/features/chat/theme/funet_conversation_theme_store.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

/// Préserve la position de lecture après ajout de contenu en haut de liste.
///
/// [previousMaxExtent] / [previousPixels] = valeurs avant le prepend.
void funetPreserveScrollAfterPrepend(
  ScrollController controller, {
  required double previousMaxExtent,
  required double previousPixels,
}) {
  if (!controller.hasClients) return;
  final pos = controller.position;
  final delta = pos.maxScrollExtent - previousMaxExtent;
  if (delta.abs() < 0.5) return;
  final next = (previousPixels + delta).clamp(
    pos.minScrollExtent,
    pos.maxScrollExtent,
  );
  controller.jumpTo(next);
}

/// Conversation messagerie classique (utilisateur ↔ utilisateur).
/// Ne pas confondre avec Omni Chat (IA).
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
    FunetConversationThemeStore.instance.hydrateFromSpaceStore(_conversationId);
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

  static const double _nearBottomThreshold = 96;

  bool get _isNearBottom {
    if (!_scrollController.hasClients) return true;
    final pos = _scrollController.position;
    return pos.maxScrollExtent - pos.pixels <= _nearBottomThreshold;
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final show = !_isNearBottom;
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
    if (jump || FunetMotion.reduce(context)) {
      _scrollController.jumpTo(target);
      return;
    }
    // Un seul animateTo à la fois — remplace une animation en cours.
    _scrollController.animateTo(
      target,
      duration: FunetMotion.medium,
      curve: FunetMotion.standardCurve,
    );
  }

  /// Défile vers le bas seulement si l’utilisateur est déjà près des récents,
  /// sauf [force] (ex. message envoyé par soi).
  void _scrollToBottomIfAppropriate({bool force = false, bool jump = false}) {
    if (!force && !_isNearBottom) return;
    _scrollToBottom(jump: jump);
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

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToBottomIfAppropriate(force: true),
    );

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
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToBottomIfAppropriate(force: true),
    );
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
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToBottomIfAppropriate(force: true),
      );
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
            padding: const EdgeInsets.only(bottom: 12),
            child: FunetConversationMessageFade(
              child: FunetSendAppear(
                animate: m.id == _animateId,
                child: ColoredBox(
                  color: highlight
                      ? FunetColorRoles.activeNavFill.withValues(alpha: 0.35)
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
          ),
        );
      }
    }
    return widgets;
  }

  Future<void> _confirmBlock() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bloquer'),
        content: Text(
          'Bloquer ${widget.user.displayName} ? '
          'Vous ne pourrez plus échanger de messages.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bloquer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await LocalRelationshipRepository.instance.block(
      MockData.currentUser.id,
      widget.user.id,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.user.displayName} a été bloqué')),
    );
  }

  void _reportConversation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signalement enregistré')),
    );
  }

  Future<void> _confirmDeleteConversation() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la discussion'),
        content: const Text(
          'Supprimer cette discussion de cet appareil ? '
          'Cette action est locale et ne peut pas être annulée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _messages.clear());
    _drafts.clear(_conversationId);
    if (!mounted) return;
    FunetBackNavigation.pop(context);
  }

  Future<void> _openThemeSelector() async {
    final store = FunetConversationThemeStore.instance;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Container(
            height: MediaQuery.sizeOf(ctx).height * 0.62,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF071018),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0x2219A9FF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    'Modifier le thème',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: FunetConversationThemeSelector(
                    selectedTheme: store.idFor(_conversationId),
                    onThemeSelected: (id) {
                      store.setTheme(_conversationId, id);
                      Navigator.of(ctx).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetConversationThemeStore.instance,
      builder: (context, _) {
        final theme =
            FunetConversationThemeStore.instance.themeFor(_conversationId);
        return FunetActiveConversationTheme(
          theme: theme,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: true,
            body: FunetConversationBackground(
              theme: theme,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    if (_searchOpen)
                      Material(
                        color: theme.inputBackground,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  style: TextStyle(color: theme.textColor),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Rechercher dans la conversation…',
                                    hintStyle: TextStyle(
                                      color: theme.secondaryTextColor,
                                    ),
                                    isDense: true,
                                  ),
                                  onChanged: _runSearch,
                                ),
                              ),
                              if (_searchHits.isNotEmpty) ...[
                                Text(
                                  '${_searchIndex + 1}/${_searchHits.length}',
                                  style: TextStyle(
                                    color: theme.secondaryTextColor,
                                    fontSize: 12,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Précédent',
                                  onPressed: () => setState(() {
                                    _searchIndex = (_searchIndex -
                                            1 +
                                            _searchHits.length) %
                                        _searchHits.length;
                                  }),
                                  icon: Icon(
                                    Icons.keyboard_arrow_up,
                                    color: theme.iconColor,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Suivant',
                                  onPressed: () => setState(() {
                                    _searchIndex =
                                        (_searchIndex + 1) %
                                            _searchHits.length;
                                  }),
                                  icon: Icon(
                                    Icons.keyboard_arrow_down,
                                    color: theme.iconColor,
                                  ),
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
                            physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics(),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              MediaQuery.sizeOf(context).width < 400
                                  ? 12
                                  : 16,
                              FunetConversationHeader.expandedHeight,
                              MediaQuery.sizeOf(context).width < 400
                                  ? 12
                                  : 16,
                              24,
                            ),
                            children: _buildMessageSlivers(),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: FunetConversationHeader(
                              scrollController: _scrollController,
                              avatar:
                                  NetworkImage(widget.user.profilePicture),
                              name: widget.user.displayName,
                              subtitle:
                                  widget.user.online ? 'en ligne' : null,
                              isOnline: widget.user.online,
                              onBack: () =>
                                  FunetBackNavigation.pop(context),
                              onProfile: () => ProfileNavigation.openUser(
                                context,
                                widget.user,
                              ),
                              onVideoCall: () => FusionCallPage.open(
                                context,
                                mode: FusionMode.video,
                                participants: [
                                  MockData.currentUser.displayName,
                                  widget.user.displayName,
                                ],
                              ),
                              onAudioCall: () => FusionCallPage.open(
                                context,
                                mode: FusionMode.vocal,
                                participants: [
                                  MockData.currentUser.displayName,
                                  widget.user.displayName,
                                ],
                              ),
                              onChangeTheme: _openThemeSelector,
                              onSearch: () => setState(
                                () => _searchOpen = !_searchOpen,
                              ),
                              onBlock: () => _confirmBlock(),
                              onReport: () => _reportConversation(),
                              onDeleteConversation: () =>
                                  _confirmDeleteConversation(),
                            ),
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
                        color: theme.inputBackground,
                        child: ListTile(
                          dense: true,
                          leading: FunetIcon(
                            FunetSymbols.forum,
                            color: FunetSemanticIconColors.comment,
                          ),
                          title: Text(
                            'Réponse à ${widget.user.displayName}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: theme.textColor,
                            ),
                          ),
                          subtitle: Text(
                            _replyPreview!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: theme.secondaryTextColor),
                          ),
                          trailing: IconButton(
                            tooltip: 'Annuler',
                            onPressed: () => setState(() {
                              _replyToId = null;
                              _replyPreview = null;
                            }),
                            icon: FunetIcon(
                              FunetSymbols.close,
                              color: theme.iconColor,
                            ),
                          ),
                        ),
                      ),
                    if (_recordingVoice)
                      Material(
                        color: theme.backgroundSecondary,
                        child: ListTile(
                          leading: FunetIcon(
                            FunetSymbols.mic,
                            color: FunetSemanticIconColors.recording,
                          ),
                          title: Text(
                            'Enregistrement vocal…',
                            style: TextStyle(color: theme.textColor),
                          ),
                          subtitle: Text(
                            'Glisser pour annuler · Micro messagerie',
                            style: TextStyle(color: theme.secondaryTextColor),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Annuler',
                                onPressed: () =>
                                    _finishVoiceMessage(send: false),
                                icon: FunetIcon(
                                  FunetSymbols.close,
                                  color: FunetSemanticIconColors.delete,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Envoyer',
                                onPressed: () =>
                                    _finishVoiceMessage(send: true),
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
                      theme: theme,
                      onSend: _sendMessage,
                      onEmoji: _openEmoji,
                      onGallery: _pickMedia,
                      onVoiceMessage: _startVoiceMessage,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MessageInputBar extends StatelessWidget {
  const _MessageInputBar({
    required this.controller,
    required this.theme,
    required this.onSend,
    required this.onEmoji,
    required this.onGallery,
    required this.onVoiceMessage,
  });

  final TextEditingController controller;
  final FunetConversationTheme theme;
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
        color: theme.backgroundSecondary.withValues(alpha: 0.94),
        border: Border(
          top: BorderSide(color: theme.inputBorder),
        ),
      ),
      child: FunetSmartInput(
        mode: FunetSmartInputMode.message,
        controller: controller,
        hintText: 'Message…',
        maxLines: 4,
        fillColor: theme.inputBackground,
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
                color: theme.secondaryIconColor,
              ),
            ),
            IconButton(
              tooltip: 'Galerie',
              onPressed: onGallery,
              icon: FunetIcon(
                FunetSymbols.image,
                color: theme.secondaryIconColor,
              ),
            ),
          ],
        ),
        onSubmit: onSend,
      ),
    );
  }
}
