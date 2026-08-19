import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/chat/effects/funet_chat_effect_overlay.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_store.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/errors/funet_user_errors.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/widgets/jarvis_floating_orb.dart';
import 'package:funet/core/messaging/funet_chat_media.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/funet_outbound_chat_service.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/messaging/send_animation/funet_global_send_animation.dart';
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
import 'package:funet/core/theme/funet_messaging_tokens.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_call_action_icons.dart';
import 'package:funet/core/widgets/funet_feedback.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/core/widgets/funet_voice_record_bar.dart';
import 'package:funet/features/chat/presentation/widgets/chat_date_separator.dart';
import 'package:funet/features/chat/presentation/widgets/chat_typing_indicator.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_composer_bar.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_media_sheet.dart';
import 'package:funet/features/chat/presentation/widgets/funet_conversation_settings_menu.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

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
    _mergeOutboundMessages();
    FunetOutboundMessageStore.instance.addListener(_onOutboundStore);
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
      _registerComposerOrigin();
      _scrollToBottom(jump: true);
    });
  }

  void _onOutboundStore() {
    if (!mounted) return;
    final before = _messages.length;
    _mergeOutboundMessages();
    if (_messages.length != before) {
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } else {
      setState(() {});
    }
  }

  void _mergeOutboundMessages() {
    final extra =
        FunetOutboundMessageStore.instance.messagesFor(widget.user.id);
    for (final m in extra) {
      if (_messages.any((e) => e.id == m.id)) {
        final i = _messages.indexWhere((e) => e.id == m.id);
        if (i >= 0) _messages[i].status = m.status;
      } else {
        _messages.add(m);
      }
    }
  }

  void _registerComposerOrigin() {
    if (!mounted) return;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    FunetGlobalSendAnimationController.instance.registerComposerOrigin(
      Offset(size.width - 36, size.height - pad.bottom - 52),
    );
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
    FunetOutboundMessageStore.instance.removeListener(_onOutboundStore);
    FunetGlobalSendAnimationController.instance.registerComposerOrigin(null);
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
    FunetChatThemeStore.instance.triggerPulse(0.55);
    final suggested = FunetChatEffectController.suggestFromText(text);
    if (suggested != null) {
      FunetChatEffectController.instance.play(suggested);
    }

    final offline = FunetOutboundChatService.instance.simulateOffline;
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

    if (offline) {
      Future<void>.delayed(const Duration(milliseconds: 280), () {
        if (!mounted) return;
        setState(() {
          final i = _messages.indexWhere((m) => m.id == id);
          if (i >= 0) _messages[i].status = FunetMessageStatus.failed;
          _animateId = null;
        });
      });
      return;
    }

    // Confirmation réelle → avion → statut « Envoyé ».
    _registerComposerOrigin();
    FunetGlobalSendAnimationController.instance.play(
      origin:
          FunetGlobalSendAnimationController.instance.registeredComposerOrigin,
      screenSize: MediaQuery.sizeOf(context),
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

  Future<void> _retrySend(FunetChatMessage m) async {
    if (m.status != FunetMessageStatus.failed) return;
    setState(() => m.status = FunetMessageStatus.sending);
    if (FunetOutboundChatService.instance.simulateOffline) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!mounted) return;
      setState(() => m.status = FunetMessageStatus.failed);
      return;
    }
    _registerComposerOrigin();
    FunetGlobalSendAnimationController.instance.play(
      origin:
          FunetGlobalSendAnimationController.instance.registeredComposerOrigin,
      screenSize: MediaQuery.sizeOf(context),
    );
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => m.status = FunetMessageStatus.sent);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => m.status = FunetMessageStatus.delivered);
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
      showFunetFeedback(
        context,
        message: result.message,
        kind: FunetFeedbackKind.error,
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

  Future<void> _openMediaMenu() async {
    await _actions.openMediaMenu(conversationId: _conversationId);
    if (!mounted) return;
    final source = await showFunetChatMediaSheet(context);
    if (source == null || !mounted) return;
    await _attachMedia(source);
  }

  Future<void> _attachMedia(FunetChatMediaSource source) async {
    try {
      final files = await FunetChatMediaService.instance.pick(source);
      if (files == null || files.isEmpty || !mounted) return;

      final isCapture = source == FunetChatMediaSource.takePhoto ||
          source == FunetChatMediaSource.recordVideo;

      for (final f in files) {
        final gate = await LocalIntegrityRepository.instance.validateUpload(
          mimeType: f.mimeType,
          sizeBytes: f.sizeBytes,
          fileName: f.name,
        );
        if (!gate.accepted) {
          if (!mounted) return;
          showFunetFeedback(
            context,
            message: gate.reason ?? FunetUserErrors.formatRejected,
            kind: FunetFeedbackKind.error,
          );
          continue;
        }
        final send = await _actions.sendMedia(
          conversationId: _conversationId,
          sizeBytes: f.sizeBytes,
          mimeType: f.mimeType,
        );
        if (!send.ok) {
          if (!mounted) return;
          showFunetFeedback(
            context,
            message: send.message,
            kind: FunetFeedbackKind.error,
          );
          continue;
        }
        final id = 'media-${DateTime.now().millisecondsSinceEpoch}-${f.name}';
        final label = f.simulated
            ? (f.isVideo ? 'Vidéo (caméra)' : 'Photo (caméra)')
            : f.name;
        setState(() {
          _messages.add(
            FunetChatMessage(
              id: id,
              text: label,
              isMine: true,
              sentAt: DateTime.now(),
              type: f.isVideo ? FunetMessageType.video : FunetMessageType.image,
              status: FunetMessageStatus.sent,
            ),
          );
        });
      }

      if (isCapture && mounted) {
        showFunetFeedback(
          context,
          message: 'Capture prête — envoi simulé (architecture médias)',
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {
      if (!mounted) return;
      final camera = source == FunetChatMediaSource.takePhoto ||
          source == FunetChatMediaSource.recordVideo;
      FunetPermissionMessages.showDenied(
        context,
        camera
            ? FunetPermissionMessages.cameraDenied
            : FunetPermissionMessages.galleryDenied,
      );
    }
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
    final choice = await showFunetBottomSheet<String>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const FunetSheetHeader(title: 'Message'),
              FunetActionTile(
                icon: FunetSymbols.mood,
                label: 'Réagir',
                leading: FunetIcon(
                  FunetSymbols.mood,
                  color: FunetSemanticIconColors.emoji,
                ),
                onTap: () => Navigator.pop(ctx, 'react'),
              ),
              FunetActionTile(
                icon: FunetSymbols.forum,
                label: 'Répondre',
                leading: FunetIcon(
                  FunetSymbols.forum,
                  color: FunetSemanticIconColors.comment,
                ),
                onTap: () => Navigator.pop(ctx, 'reply'),
              ),
              FunetActionTile(
                icon: FunetSymbols.history,
                label: 'Copier',
                onTap: () => Navigator.pop(ctx, 'copy'),
              ),
              FunetActionTile(
                icon: FunetSymbols.share,
                label: 'Transférer',
                leading: FunetIcon(
                  FunetSymbols.share,
                  color: FunetSemanticIconColors.share,
                ),
                onTap: () => Navigator.pop(ctx, 'forward'),
              ),
              if (message.isMine)
                FunetActionTile(
                  icon: FunetSymbols.edit,
                  label: 'Modifier',
                  onTap: () => Navigator.pop(ctx, 'edit'),
                ),
              FunetActionTile(
                icon: FunetSymbols.close,
                label: 'Supprimer pour moi',
                destructive: true,
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
              if (message.isMine)
                FunetActionTile(
                  icon: FunetSymbols.close,
                  label: 'Supprimer pour tout le monde',
                  destructive: true,
                  onTap: () => Navigator.pop(ctx, 'delete_all'),
                ),
              if (!message.isMine)
                FunetActionTile(
                  icon: FunetSymbols.shield,
                  label: 'Signaler',
                  destructive: true,
                  onTap: () => Navigator.pop(ctx, 'report'),
                ),
              const SizedBox(height: 8),
            ],
          ),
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
          FunetChatThemeStore.instance.triggerPulse(
            emoji.contains('❤') ? 0.85 : 0.4,
          );
          if (emoji.contains('❤')) {
            FunetChatEffectController.instance
                .play(FunetChatScreenEffect.hearts);
          } else if (emoji.contains('⭐') || emoji.contains('🔥')) {
            FunetChatEffectController.instance
                .play(FunetChatScreenEffect.goldenSpark);
          } else if (emoji.contains('😂')) {
            FunetChatEffectController.instance
                .play(FunetChatScreenEffect.confetti);
          } else if (emoji.contains('😮')) {
            FunetChatEffectController.instance
                .play(FunetChatScreenEffect.energyPulse);
          } else if (emoji.contains('😢')) {
            FunetChatEffectController.instance.play(FunetChatScreenEffect.wave);
          }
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
          showFunetFeedback(
            context,
            message: 'Copié',
            kind: FunetFeedbackKind.success,
          );
        }
      case 'forward':
        if (mounted) {
          showFunetFeedback(
            context,
            message: 'Transfert prêt (sélection à venir)',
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
          final ok = await showFunetConfirmDialog(
            context,
            title: 'Supprimer pour tout le monde ?',
            message: 'Cette action est définitive.',
            confirmLabel: 'Supprimer',
            destructive: true,
          );
          if (ok == true) {
            setState(() => message.isDeleted = true);
          }
        }
      case 'report':
        if (mounted) {
          showFunetFeedback(
            context,
            message: 'Signalement enregistré',
            kind: FunetFeedbackKind.success,
          );
        }
    }
  }

  List<_ThreadEntry> _buildThreadEntries() {
    final entries = <_ThreadEntry>[];
    DateTime? lastDay;
    final groups = groupMessagesVisually(_messages);
    for (final group in groups) {
      final day = group.messages.first.sentAt;
      final dayKey = DateTime(day.year, day.month, day.day);
      if (lastDay == null || lastDay != dayKey) {
        entries.add(_ThreadEntry.date(FunetChatDateSeparator.labelFor(day)));
        lastDay = dayKey;
      }
      for (var i = 0; i < group.messages.length; i++) {
        final m = group.messages[i];
        final isFirst = i == 0;
        final isLast = i == group.messages.length - 1;
        entries.add(
          _ThreadEntry.message(
            message: m,
            showAvatar: isFirst,
            showSenderName: isFirst,
            showTime: isLast,
            groupPosition: resolveMessageGroupPosition(
              index: i,
              length: group.messages.length,
            ),
            bottomGap: isLast
                ? FunetMessagingTokens.messageGapGroup
                : FunetMessagingTokens.messageGapTight,
          ),
        );
      }
    }
    return entries;
  }

  Widget _buildThreadItem(_ThreadEntry entry) {
    if (entry.isDate) {
      return FunetChatDateSeparator(label: entry.dateLabel!);
    }
    final m = entry.message!;
    final highlight =
        _searchHits.isNotEmpty && m.id == _searchHits[_searchIndex];
    return Padding(
      padding: EdgeInsets.only(bottom: entry.bottomGap),
      child: FunetSendAppear(
        animate: m.id == _animateId,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: highlight
                ? FunetColorRoles.activeNavFill.withOpacity(0.28)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: FunetFlowBubble(
            message: m,
            showTail: false,
            showTime: entry.showTime,
            showAvatar: entry.showAvatar,
            showSenderName: entry.showSenderName,
            groupPosition: entry.groupPosition,
            senderName: m.isMine
                ? MockData.currentUser.displayName
                : widget.user.displayName,
            senderAvatarUrl: m.isMine
                ? MockData.currentUser.profilePicture
                : widget.user.profilePicture,
            senderOnline:
                m.isMine ? MockData.currentUser.online : widget.user.online,
            onAvatarTap: m.isMine
                ? null
                : () => ProfileNavigation.openUser(context, widget.user),
            onLongPress: () => _onLongPress(m),
            onRetry: () => _retrySend(m),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildThreadEntries();
    final narrow = MediaQuery.sizeOf(context).width < 400;

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.chat,
        conversationId: widget.user.id,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _ConversationTopBar(
                    user: widget.user,
                    conversationId: widget.user.id,
                    onSearch: () => setState(() => _searchOpen = !_searchOpen),
                    onClearConversation: () {
                      setState(() {
                        _messages.clear();
                        _searchHits = const [];
                        _searchIndex = 0;
                        _replyToId = null;
                        _replyPreview = null;
                      });
                      showFunetFeedback(
                        context,
                        message: 'Conversation effacée sur cet appareil',
                      );
                    },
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
                            icon: const FunetIcon(FunetSymbols.chevronUp),
                          ),
                          IconButton(
                            tooltip: 'Suivant',
                            onPressed: () => setState(() {
                              _searchIndex =
                                  (_searchIndex + 1) % _searchHits.length;
                            }),
                            icon: const FunetIcon(FunetSymbols.chevronDown),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    ListView.builder(
                      controller: _scrollController,
                      itemCount: entries.length,
                      cacheExtent: 480,
                      padding: EdgeInsets.fromLTRB(
                        narrow ? 14 : 18,
                        14,
                        narrow ? 14 : 18,
                        28,
                      ),
                      itemBuilder: (context, index) =>
                          _buildThreadItem(entries[index]),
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
                _ReplyBanner(
                  peerName: widget.user.displayName,
                  preview: _replyPreview!,
                  onClose: () => setState(() {
                    _replyToId = null;
                    _replyPreview = null;
                  }),
                ),
              if (_recordingVoice)
                FunetVoiceRecordBar(
                  onCancel: () => _finishVoiceMessage(send: false),
                  onSend: () => _finishVoiceMessage(send: true),
                )
              else ...[
                AnimatedSize(
                  duration: FunetMotion.duration(
                    context,
                    FunetMotion.standard,
                  ),
                  curve: FunetMotion.curve(context),
                  child: ChatTypingIndicator(
                    participants: _typing.participants,
                  ),
                ),
                FunetChatComposerBar(
                  controller: _inputController,
                  onSend: _sendMessage,
                  onCamera: _openMediaMenu,
                  onVoiceMessage: _startVoiceMessage,
                ),
              ],
            ],
          ),
            ),
            const FunetChatEffectOverlay(),
            // JARVIS dans la conversation — orb discrète + écoute premium.
            const JarvisFloatingOrb(),
          ],
        ),
      ),
    );
  }
}

class _ConversationTopBar extends StatelessWidget {
  const _ConversationTopBar({
    required this.user,
    required this.onSearch,
    this.conversationId,
    this.onClearConversation,
  });

  final UserProfile user;
  final VoidCallback onSearch;
  final String? conversationId;
  final VoidCallback? onClearConversation;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetChatThemeStore.instance,
      builder: (context, _) => _buildBar(context),
    );
  }

  Widget _buildBar(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 400;
    final theme = FunetChatThemeStore.instance.themeForConversation(
      conversationId,
    );
    final lightBg = theme.bubble.backdropLuminance > 0.42;
    final titleColor =
        lightBg ? const Color(0xFF111827) : FunetColors.white;
    final mutedColor = lightBg
        ? const Color(0xFF6B7280)
        : FunetColorRoles.tertiaryText;
    final borderColor = lightBg
        ? Colors.black.withOpacity(0.08)
        : FunetColorRoles.neutralBorderSubtle;
    final capsuleSize = compact ? 32.0 : 36.0;

    return Container(
      padding: EdgeInsets.fromLTRB(compact ? 2 : 4, 6, compact ? 4 : 8, 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          FunetBackIconButton(size: capsuleSize),
          Flexible(
            child: GestureDetector(
              onTap: () => ProfileNavigation.openUser(context, user),
              behavior: HitTestBehavior.opaque,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: compact ? 16 : 20,
                    backgroundImage: NetworkImage(user.profilePicture),
                  ),
                  SizedBox(width: compact ? 8 : 10),
                  Expanded(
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
                            color: titleColor,
                          ),
                        ),
                        Text(
                          user.online ? 'En ligne' : 'Vu récemment',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: user.online
                                ? FunetSemanticIconColors.online
                                : mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          FunetCallActionButton(
            kind: FunetCallActionKind.video,
            size: capsuleSize,
            onPressed: () => FusionCallPage.open(
              context,
              mode: FusionMode.video,
              participants: [
                MockData.currentUser.displayName,
                user.displayName,
              ],
            ),
          ),
          FunetCallActionButton(
            kind: FunetCallActionKind.audio,
            size: capsuleSize,
            onPressed: () => FusionCallPage.open(
              context,
              mode: FusionMode.vocal,
              participants: [
                MockData.currentUser.displayName,
                user.displayName,
              ],
            ),
          ),
          FunetCircleActionButton(
            icon: FunetSymbols.moreVert,
            size: capsuleSize,
            tooltip: 'Paramètres de la conversation',
            filled: true,
            onPressed: () => showFunetConversationSettingsMenu(
              context: context,
              peer: user,
              conversationId: conversationId ?? user.id,
              onSearch: onSearch,
              onClearConversation: onClearConversation,
            ),
          ),
        ],
      ),
    );
  }
}

/// Entrée aplatie du fil — date ou message (ListView.builder).
class _ThreadEntry {
  const _ThreadEntry._({
    this.message,
    this.dateLabel,
    this.showAvatar = false,
    this.showSenderName = false,
    this.showTime = false,
    this.groupPosition = MessageGroupPosition.single,
    this.bottomGap = 0,
  });

  factory _ThreadEntry.date(String label) => _ThreadEntry._(dateLabel: label);

  factory _ThreadEntry.message({
    required FunetChatMessage message,
    required bool showAvatar,
    required bool showSenderName,
    required bool showTime,
    required MessageGroupPosition groupPosition,
    required double bottomGap,
  }) =>
      _ThreadEntry._(
        message: message,
        showAvatar: showAvatar,
        showSenderName: showSenderName,
        showTime: showTime,
        groupPosition: groupPosition,
        bottomGap: bottomGap,
      );

  final FunetChatMessage? message;
  final String? dateLabel;
  final bool showAvatar;
  final bool showSenderName;
  final bool showTime;
  final MessageGroupPosition groupPosition;
  final double bottomGap;

  bool get isDate => dateLabel != null;
}

/// Bandeau réponse premium.
class _ReplyBanner extends StatelessWidget {
  const _ReplyBanner({
    required this.peerName,
    required this.preview,
    required this.onClose,
  });

  final String peerName;
  final String preview;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: FunetMessagingTokens.composerDockFill.withOpacity(0.92),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: FunetColorRoles.activeIndicator.withOpacity(0.35),
              width: 1.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 36,
              decoration: BoxDecoration(
                color: FunetColorRoles.activeIndicator,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Réponse à $peerName',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: FunetColorRoles.activeIndicator,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Annuler',
              onPressed: onClose,
              icon: const FunetIcon(FunetSymbols.close),
            ),
          ],
        ),
      ),
    );
  }
}
