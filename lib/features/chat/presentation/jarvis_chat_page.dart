import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/funet_jarvis_runtime.dart';
import 'package:funet/core/messaging/messaging_access.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/jarvis_voice_preferences.dart';
import 'package:funet/core/platform/funet_permission_messages.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_error_state.dart';
import 'package:funet/core/widgets/funet_feedback.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_models.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_session.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_message_actions.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_streaming_text.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_workspace_panel.dart';
import 'package:funet/features/chat/presentation/widgets/jarvis_thinking_indicator.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

class JarvisChatPage extends StatefulWidget {
  const JarvisChatPage({super.key, this.embedded = false});

  final bool embedded;

  static void open(BuildContext context) {
    pushFunetPage(context, const JarvisChatPage());
  }

  @override
  State<JarvisChatPage> createState() => _JarvisChatPageState();
}

class _JarvisChatPageState extends State<JarvisChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focus = FocusNode();
  final _session = JarvisConversationSession.shared;
  final _cancelStream = ValueNotifier<bool>(false);

  var _phase = JarvisGenerationPhase.done;
  var _generating = false;
  var _listeningId = '';
  var _lastUserFromVoice = false;
  String? _streamingMessageId;
  var _availability = _JarvisAvailability.checking;

  static const _suggestions = [
    'Que peux-tu faire dans FUNET ?',
    'Ouvre mes nouveaux messages',
    'Aide-moi à créer une publication',
    'Recherche un utilisateur',
  ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    _session.addListener(_onSession);
    _probeAvailability();
  }

  void _onSession() {
    if (mounted) setState(() {});
  }

  Future<void> _probeAvailability() async {
    setState(() => _availability = _JarvisAvailability.checking);
    final ok = await JarvisClient().ping();
    if (!mounted) return;
    setState(() {
      _availability =
          ok ? _JarvisAvailability.available : _JarvisAvailability.offline;
    });
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    _controller.dispose();
    _scrollController.dispose();
    _focus.dispose();
    _cancelStream.dispose();
    BackgroundVoiceService.instance.textToSpeech.stop();
    super.dispose();
  }

  Map<String, dynamic> _contextPayload() {
    final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 3;
    ContextEngine.instance.updateContext(
      currentTabIndex: tab,
      currentScreen: ContextEngine.screenForTab(tab),
    );
    final snap = ContextEngine.instance.getRealtimeState();
    snap['conversation_history'] = _session.contextWindow();
    snap['conversation_id'] = _session.active.id;
    return snap;
  }

  Future<void> _send({
    String? overrideText,
    bool regenerate = false,
    bool fromVoice = false,
  }) async {
    final text = (overrideText ?? _controller.text).trim();
    if (text.isEmpty || _generating) return;

    await BackgroundVoiceService.instance.textToSpeech.stop();
    if (!mounted) return;
    if (_listeningId.isNotEmpty) {
      setState(() => _listeningId = '');
    }

    if (!regenerate) {
      _lastUserFromVoice = fromVoice;
      final userId = 'u-${DateTime.now().microsecondsSinceEpoch}';
      _session.addMessage(
        JarvisChatMessage(
          id: userId,
          role: JarvisMessageRole.user,
          text: text,
          fromVoice: fromVoice,
          messageType: fromVoice
              ? JarvisMessageType.voiceTranscript
              : JarvisMessageType.text,
        ),
      );
      _controller.clear();
    }

    setState(() {
      _generating = true;
      _phase = JarvisGenerationPhase.thinking;
      _cancelStream.value = false;
    });
    _scrollToEnd();

    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    if (_cancelStream.value) {
      _finishIdle(stopped: true);
      return;
    }
    setState(() => _phase = JarvisGenerationPhase.writing);

    // Étape 1 — unique local intelligence entry, then cloud Core.
    var reply = '';
    final local = await FunetJarvisRuntime.instance.tryLocalInteract(
      text,
      context: mounted ? context : null,
      dispatchPreparedAction: false,
    );
    if (local != null && local.message.trim().isNotEmpty) {
      reply = local.message.trim();
    } else {
      final response = await JarvisClient().sendChat(
        userId: MockData.currentUser.id,
        message: text,
        context: _contextPayload(),
      );
      reply = response.reply.trim();
      final unavailable = response.isUnavailable ||
          reply.toLowerCase().contains('indisponible') ||
          reply.toLowerCase().contains('impossible de joindre');
      if (unavailable) {
        if (!mounted) return;
        if (_cancelStream.value) {
          _finishIdle(stopped: true);
          return;
        }
        final id = 'j-err-${DateTime.now().microsecondsSinceEpoch}';
        _session.addMessage(
          JarvisChatMessage(
            id: id,
            role: JarvisMessageRole.jarvis,
            text: 'Jarvis est momentanément indisponible.',
            isError: true,
          ),
        );
        setState(() {
          _generating = false;
          _phase = JarvisGenerationPhase.error;
          _streamingMessageId = null;
          _availability = _JarvisAvailability.unavailable;
        });
        _scrollToEnd();
        return;
      }
    }

    if (!mounted) return;

    if (_cancelStream.value) {
      _finishIdle(stopped: true);
      return;
    }

    final resolvedReply = reply.trim();
    if (resolvedReply.isEmpty) {
      setState(() {
        _generating = false;
        _phase = JarvisGenerationPhase.error;
        _streamingMessageId = null;
      });
      return;
    }

    setState(() => _availability = _JarvisAvailability.available);

    final id = 'j-${DateTime.now().microsecondsSinceEpoch}';
    final source = _detectOfficialSource(text, resolvedReply);
    final lastUser = _session.messages.reversed
        .where((m) => m.role == JarvisMessageRole.user)
        .map((m) => m.id)
        .firstOrNull;
    _session.addMessage(
      JarvisChatMessage(
        id: id,
        role: JarvisMessageRole.jarvis,
        text: '',
        isStreaming: true,
        sourceLabel: source,
        parentMessageId: lastUser,
      ),
    );
    setState(() {
      _phase = JarvisGenerationPhase.responding;
      _streamingMessageId = id;
    });
    _scrollToEnd();

    // Streaming is driven by JarvisStreamingText in the list.
    _pendingFullReply = resolvedReply;
    _pendingStreamId = id;
    setState(() {});
  }

  String? _pendingFullReply;
  String? _pendingStreamId;

  String? _detectOfficialSource(String question, String reply) {
    final q = question.toLowerCase();
    final r = reply.toLowerCase();
    final aboutCompany = q.contains('funet') ||
        q.contains('billy') ||
        q.contains('neville') ||
        q.contains('jarvis') ||
        q.contains('fondateur') ||
        q.contains('fortune') ||
        q.contains('mission') ||
        q.contains('vision') ||
        q.contains('leur');
    if (!aboutCompany) return null;
    if (r.contains('pas rendue publique') ||
        r.contains('fusion internet') ||
        r.contains('cerveau de funet') ||
        r.contains('décembre 2025') ||
        r.contains('decembre 2025') ||
        r.contains('billy kukaba') ||
        r.contains('neville kukaba')) {
      return 'Source : Base officielle FUNET';
    }
    return null;
  }

  void _onStreamComplete(String messageId) {
    _session.updateMessage(messageId, (m) {
      m.isStreaming = false;
      if (_cancelStream.value) m.isStopped = true;
    });
    final fullText = _session.messages
        .where((m) => m.id == messageId)
        .map((m) => m.text)
        .firstOrNull;
    setState(() {
      _generating = false;
      _phase = _cancelStream.value
          ? JarvisGenerationPhase.stopped
          : JarvisGenerationPhase.done;
      _streamingMessageId = null;
      _pendingFullReply = null;
      _pendingStreamId = null;
    });
    _scrollToEnd();

    final shouldSpeak = !_cancelStream.value &&
        fullText != null &&
        fullText.trim().isNotEmpty &&
        JarvisVoicePreferences.instance.shouldAutoSpeak(
          userSpoke: _lastUserFromVoice,
        );
    if (shouldSpeak) {
      _listenById(messageId, fullText);
    }
  }

  Future<void> _listenById(String messageId, String text) async {
    final tts = BackgroundVoiceService.instance.textToSpeech;
    if (!mounted) return;
    setState(() => _listeningId = messageId);
    await tts.speakAndWait(text);
    if (mounted) setState(() => _listeningId = '');
  }

  void _stopGeneration() {
    _cancelStream.value = true;
    final id = _streamingMessageId;
    if (id != null) {
      _session.updateMessage(id, (m) {
        m.isStreaming = false;
        m.isStopped = true;
      });
    }
    setState(() {
      _generating = false;
      _phase = JarvisGenerationPhase.stopped;
      _streamingMessageId = null;
    });
  }

  void _finishIdle({bool stopped = false}) {
    if (!mounted) return;
    setState(() {
      _generating = false;
      _phase =
          stopped ? JarvisGenerationPhase.stopped : JarvisGenerationPhase.done;
      _streamingMessageId = null;
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: FunetMotion.duration(context, FunetMotion.standard),
        curve: FunetMotion.curve(context),
      );
    });
  }

  Future<void> _listen(JarvisChatMessage message) async {
    final tts = BackgroundVoiceService.instance.textToSpeech;
    if (_listeningId == message.id) {
      await tts.stop();
      if (!mounted) return;
      setState(() => _listeningId = '');
      return;
    }
    setState(() => _listeningId = message.id);
    await tts.speakAndWait(message.text);
    if (mounted) setState(() => _listeningId = '');
  }

  Future<void> _openWorkspace() async {
    await JarvisWorkspacePanel.open(context, session: _session);
    if (mounted) setState(() {});
  }

  Future<void> _confirmDeleteMessage(JarvisChatMessage message) async {
    final isUser = message.role == JarvisMessageRole.user;
    final choice = await showFunetBottomSheet<String>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetSheetHeader(
                title: isUser
                    ? 'Supprimer ce message ?'
                    : 'Supprimer cette réponse de Jarvis ?',
              ),
              FunetActionTile(
                icon: FunetSymbols.delete,
                label: isUser
                    ? 'Supprimer seulement mon message'
                    : 'Supprimer seulement la réponse de Jarvis',
                onTap: () => Navigator.pop(ctx, 'one'),
              ),
              FunetActionTile(
                icon: FunetSymbols.delete,
                label: 'Supprimer les deux messages du tour',
                onTap: () => Navigator.pop(ctx, 'turn'),
              ),
              FunetActionTile(
                icon: FunetSymbols.delete,
                label: 'Supprimer toute la conversation',
                destructive: true,
                onTap: () => Navigator.pop(ctx, 'conversation'),
              ),
              FunetActionTile(
                icon: FunetSymbols.close,
                label: 'Annuler',
                onTap: () => Navigator.pop(ctx),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'one':
        _session.softDeleteMessage(message.id);
      case 'turn':
        _session.softDeleteTurn(message.id);
      case 'conversation':
        final ok = await showFunetConfirmDialog(
          context,
          title: 'Supprimer cette conversation ?',
          message:
              'Les autres conversations et projets ne seront pas supprimés.',
          confirmLabel: 'Supprimer',
          destructive: true,
        );
        if (ok == true) {
          final id = _session.active.id;
          _session.moveConversationToTrash(id);
          if (!mounted) return;
          showFunetFeedback(
            context,
            message: 'Conversation déplacée vers la corbeille',
            kind: FunetFeedbackKind.cancel,
            actionLabel: 'Annuler',
            onAction: () => _session.restoreConversation(id),
          );
        }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final messages = _session.messages;
    final showWelcome = _session.showWelcomeHome && !_generating;

    final body = Column(
      children: [
        _topBar(),
        _availabilityBanner(),
        Expanded(
          child: showWelcome
              ? _welcomeHome(context)
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: messages.length +
                      (_generating && _streamingMessageId == null ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= messages.length) {
                      return JarvisThinkingIndicator(phase: _phase);
                    }
                    final message = messages[index];
                    if (message.role == JarvisMessageRole.user) {
                      return FunetSendAppear(
                        animate: index == messages.length - 1,
                        child: GestureDetector(
                          onLongPress: () => _confirmDeleteMessage(message),
                          child: _UserBubble(
                            text: message.text,
                            fromVoice: message.fromVoice,
                          ),
                        ),
                      );
                    }
                    return FunetSendAppear(
                      animate: index == messages.length - 1,
                      child: GestureDetector(
                        onLongPress: () => _confirmDeleteMessage(message),
                        child: _JarvisTurn(
                          message: message,
                          streamingFullText: message.id == _pendingStreamId
                              ? _pendingFullReply
                              : null,
                          cancelStream: _cancelStream,
                          listening: _listeningId == message.id,
                          onStreamChunk: (text) {
                            _session.updateMessage(
                              message.id,
                              (m) => m.text = text,
                            );
                          },
                          onStreamComplete: () =>
                              _onStreamComplete(message.id),
                          onCopy: () =>
                              copyJarvisText(context, message.text),
                          onUseful: () {
                            _session.updateMessage(message.id, (m) {
                              m.feedback = JarvisFeedback.useful;
                            });
                            setState(() {});
                          },
                          onNotUseful: () {
                            _session.updateMessage(message.id, (m) {
                              m.feedback = JarvisFeedback.notUseful;
                            });
                            setState(() {});
                          },
                          onRegenerate: () {
                            final lastUser = messages.reversed
                                .where(
                                    (m) => m.role == JarvisMessageRole.user)
                                .map((m) => m.text)
                                .firstOrNull;
                            if (lastUser != null) {
                              _send(
                                  overrideText: lastUser, regenerate: true);
                            }
                          },
                          onListen: () => _listen(message),
                          onRetry: message.isError
                              ? () {
                                  final lastUser = messages.reversed
                                      .where(
                                        (m) =>
                                            m.role == JarvisMessageRole.user,
                                      )
                                      .map((m) => m.text)
                                      .firstOrNull;
                                  if (lastUser != null) {
                                    _send(
                                      overrideText: lastUser,
                                      regenerate: true,
                                    );
                                  }
                                }
                              : null,
                        ),
                      ),
                    );
                  },
                ),
        ),
        _composer(),
      ],
    );

    if (widget.embedded) {
      return Material(
        color: FunetColors.background,
        child: body,
      );
    }

    return Scaffold(
      backgroundColor: FunetColors.background,
      body: SafeArea(child: body),
    );
  }

  Widget _availabilityBanner() {
    if (_availability == _JarvisAvailability.offline) {
      return FunetErrorState.offline(
        compact: true,
        onRetry: _probeAvailability,
      );
    }
    if (_availability == _JarvisAvailability.unavailable) {
      return FunetErrorState.unavailable(
        compact: true,
        onRetry: _probeAvailability,
      );
    }
    if (_availability == _JarvisAvailability.checking) {
      return const FunetErrorState.reconnecting(compact: true);
    }

    final contextLabel =
        ContextEngine.instance.getRealtimeState()['current_screen'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          Text(
            'Disponible',
            style: TextStyle(
              fontSize: 11,
              color: FunetColorRoles.onlineState,
            ),
          ),
          const Spacer(),
          if (contextLabel is String && contextLabel.isNotEmpty)
            Text(
              'Contexte : ${ContextEngine.screenForTab(
                FunetRootScope.maybeOf(context)?.currentIndex ?? 3,
              )}',
              style: TextStyle(
                fontSize: 11,
                color: FunetColorRoles.tertiaryText,
              ),
            ),
        ],
      ),
    );
  }

  Widget _welcomeHome(BuildContext context) {
    final first = firstNameFromDisplayName(MockData.currentUser.displayName);
    final greeting = first.isEmpty ? 'Bonjour' : 'Bonjour $first';
    final reduce = FunetMotion.reduce(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedOpacity(
                opacity: 1,
                duration:
                    reduce ? Duration.zero : const Duration(milliseconds: 280),
                child: Text(
                  greeting,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Je suis Jarvis, votre assistant intelligent dans FUNET.\n'
                'Je peux vous aider à discuter, créer, rechercher et agir '
                'dans l’application.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: FunetColorRoles.secondaryText,
                      height: 1.45,
                    ),
              ),
              const SizedBox(height: 22),
              _suggestionsRow(),
              const SizedBox(height: 16),
              Text(
                'Jarvis demande votre confirmation avant toute action sensible.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Ouvrir les conversations, projets et paramètres Jarvis',
            child: IconButton(
              tooltip: 'Ouvrir les conversations, projets et paramètres Jarvis',
              onPressed: _openWorkspace,
              icon: const FunetIcon(FunetSymbols.history),
            ),
          ),
          if (!widget.embedded)
            IconButton(
              tooltip: 'Retour',
              onPressed: () => Navigator.maybePop(context),
              icon: const FunetIcon(FunetSymbols.arrowBack),
            ),
          Expanded(
            child: Text(
              widget.embedded ? 'IA Conversationnelle' : 'Jarvis',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          if (_listeningId.isNotEmpty)
            IconButton(
              tooltip: 'Arrêter la lecture',
              onPressed: () async {
                await BackgroundVoiceService.instance.textToSpeech.stop();
                if (mounted) setState(() => _listeningId = '');
              },
              icon: const FunetIcon(
                FunetSymbols.stop,
                color: FunetColorRoles.destructiveAction,
              ),
            ),
          IconButton(
            tooltip: 'Nouvelle conversation',
            onPressed: () {
              if (_generating) _stopGeneration();
              _session.newConversation();
              setState(() => _phase = JarvisGenerationPhase.done);
            },
            icon: const FunetIcon(FunetSymbols.add),
          ),
        ],
      ),
    );
  }

  Widget _suggestionsRow() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in _suggestions)
          Semantics(
            button: true,
            label: s,
            child: ActionChip(
              label: Text(s, style: const TextStyle(fontSize: 12)),
              onPressed: () => _send(overrideText: s),
              backgroundColor: FunetColorRoles.neutralSurface,
              side: BorderSide(
                color: FunetColorRoles.neutralBorderSubtle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _composer() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: FunetSmartInputShortcuts(
          onSend: () => _send(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                tooltip: 'Ajouter une image',
                onPressed: _generating ? null : _pickImageForJarvis,
                icon: const FunetIcon(
                  FunetSymbols.add,
                  color: FunetColorRoles.neutralIcon,
                ),
              ),
              Expanded(
                child: _generating
                    ? Row(
                        children: [
                          Expanded(
                            child: Text(
                              _phase == JarvisGenerationPhase.thinking
                                  ? 'Jarvis réfléchit…'
                                  : 'Jarvis écrit…',
                              style: TextStyle(
                                color: FunetColorRoles.secondaryText,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Arrêter la génération',
                            onPressed: _stopGeneration,
                            icon: const FunetIcon(
                              FunetSymbols.stop,
                              color: FunetColorRoles.destructiveAction,
                            ),
                          ),
                        ],
                      )
                    : FunetSmartInput(
                        mode: FunetSmartInputMode.jarvis,
                        controller: _controller,
                        focusNode: _focus,
                        minLines: 1,
                        maxLines: 6,
                        onSubmit: (submit) => _send(
                          overrideText: submit.text,
                          fromVoice: submit.fromVoice,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImageForJarvis() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final name = result.files.first.name;
      final t = _controller;
      final insert = name.isEmpty ? '[image]' : '[image: $name]';
      final sel = t.selection;
      final start = sel.isValid ? sel.start : t.text.length;
      final end = sel.isValid ? sel.end : t.text.length;
      final next = t.text.replaceRange(start, end, insert);
      t.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: start + insert.length),
      );
    } catch (_) {
      if (!mounted) return;
      FunetPermissionMessages.showDenied(
        context,
        FunetPermissionMessages.galleryDenied,
      );
    }
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text, this.fromVoice = false});
  final String text;
  final bool fromVoice;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurfaceStrong,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (fromVoice)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunetIcon(
                      FunetSymbols.mic,
                      size: 14,
                      color: FunetColorRoles.tertiaryText,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Vocal',
                      style: TextStyle(
                        fontSize: 11,
                        color: FunetColorRoles.tertiaryText,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              text,
              style: const TextStyle(
                color: FunetColorRoles.textPrimary,
                fontSize: 15,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JarvisTurn extends StatelessWidget {
  const _JarvisTurn({
    required this.message,
    required this.cancelStream,
    required this.listening,
    required this.onCopy,
    required this.onUseful,
    required this.onNotUseful,
    required this.onRegenerate,
    required this.onListen,
    required this.onStreamChunk,
    required this.onStreamComplete,
    this.streamingFullText,
    this.onRetry,
  });

  final JarvisChatMessage message;
  final String? streamingFullText;
  final ValueNotifier<bool> cancelStream;
  final bool listening;
  final VoidCallback onCopy;
  final VoidCallback onUseful;
  final VoidCallback onNotUseful;
  final VoidCallback onRegenerate;
  final VoidCallback onListen;
  final ValueChanged<String> onStreamChunk;
  final VoidCallback onStreamComplete;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '✦ Jarvis',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: FunetColorRoles.secondaryText,
                ),
              ),
              if (message.isStopped) ...[
                const SizedBox(width: 8),
                Text(
                  'Réponse arrêtée',
                  style: TextStyle(
                    fontSize: 12,
                    color: FunetColorRoles.tertiaryText,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (streamingFullText != null && message.isStreaming)
            JarvisStreamingText(
              fullText: streamingFullText!,
              cancelled: cancelStream,
              onChunk: onStreamChunk,
              onComplete: onStreamComplete,
            )
          else
            SelectableText(
              message.text,
              style: const TextStyle(
                color: FunetColorRoles.textPrimary,
                fontSize: 15.5,
                height: 1.45,
              ),
            ),
          if (message.sourceLabel != null) ...[
            const SizedBox(height: 8),
            Text(
              message.sourceLabel!,
              style: TextStyle(
                fontSize: 11.5,
                color: FunetColorRoles.tertiaryText,
              ),
            ),
          ],
          if (message.isError && onRetry != null) ...[
            const SizedBox(height: 10),
            FunetButton(
              label: 'Réessayer',
              compact: true,
              onPressed: onRetry,
              variant: FunetButtonVariant.outline,
            ),
          ] else if (!message.isStreaming && message.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            JarvisMessageActions(
              message: message,
              listening: listening,
              onCopy: onCopy,
              onUseful: onUseful,
              onNotUseful: onNotUseful,
              onRegenerate: onRegenerate,
              onListen: onListen,
            ),
          ],
        ],
      ),
    );
  }
}

enum _JarvisAvailability { available, checking, offline, unavailable }
