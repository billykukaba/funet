import 'package:flutter/material.dart';
import 'package:funet/core/live/funet_live_player.dart';
import 'package:funet/core/live/funet_live_session_store.dart';
import 'package:funet/core/live/jarvis_short_live_proposal.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_brand_accents.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/widgets/funet_live_recording_badge.dart';
import 'package:funet/core/widgets/funet_publication_corner_accent.dart';
import 'package:funet/core/widgets/funet_send_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/flow/presentation/live_participation_store.dart';
import 'package:funet/core/publications/widgets/publication_type_label.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';

class LiveViewPage extends StatefulWidget {
  const LiveViewPage({super.key, required this.stream});

  final LiveStream stream;

  static void open(BuildContext context, LiveStream stream) {
    openFunetFullscreen(context, LiveViewPage(stream: stream));
  }

  @override
  State<LiveViewPage> createState() => _LiveViewPageState();
}

class _LiveViewPageState extends State<LiveViewPage> {
  final _commentController = TextEditingController();
  final _commentScroll = ScrollController();
  late List<LiveComment> _comments;
  final _participation = LiveParticipationStore.instance;

  LiveStream get stream => widget.stream;
  bool get _isHost => LiveMockData.isHost(stream);

  @override
  void initState() {
    super.initState();
    FunetLiveSessionStore.instance.ensureFromStream(
      id: stream.id,
      title: stream.title,
      authorName: stream.authorHandle,
      authorAvatar: stream.authorAvatar,
      mediaUrl: stream.mediaUrl,
      startedAt: stream.startedAt,
      viewerCount: stream.viewerCount,
    );
    ContextEngine.instance.updateContext(
      watchingLiveId: stream.id,
      watchingLiveTitle: stream.title,
    );
    _comments = List.of(LiveMockData.commentsFor(stream.id));
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollComments());
  }

  Future<void> _endLive() async {
    final pub =
        await FunetLiveSessionStore.instance.endLiveAsHost(stream.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (pub != null && mounted) {
      await showJarvisShortLiveProposal(context, publishedLive: pub);
    }
  }

  @override
  void dispose() {
    ContextEngine.instance.updateContext(clearWatchingLive: true);
    _commentController.dispose();
    _commentScroll.dispose();
    super.dispose();
  }

  void _scrollComments() {
    if (!_commentScroll.hasClients) return;
    _commentScroll.animateTo(
      _commentScroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _comments.add(
        LiveComment(
          id: 'local-${DateTime.now().millisecondsSinceEpoch}',
          author: 'Vous',
          text: text,
          isMine: true,
          sentAt: DateTime.now(),
        ),
      );
      _commentController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollComments());
  }

  void _requestParticipation() {
    _participation.requestParticipation(stream.id, 'Vous');
    setState(() {});
  }

  void _authorizeParticipation() {
    _participation.authorize(stream.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final target = FunetContentTarget.fromLiveStream(stream);
    final reactions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: stream.likeLabel,
      commentLabel: '${_comments.length}',
    );
    final pendingRequest = _participation.pendingRequestFor(stream.id);
    final authorized = _participation.authorizedParticipantFor(stream.id);

    return Scaffold(
      backgroundColor: FunetColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: _LiveVideoSection(
                stream: stream,
                reactions: reactions,
                isHost: _isHost,
                pendingRequest: pendingRequest,
                authorizedParticipant: authorized,
                onRequestParticipation: _requestParticipation,
                onAuthorizeParticipation: _authorizeParticipation,
                onEndLive: _isHost ? _endLive : null,
              ),
            ),
            Expanded(
              flex: 5,
              child: _LiveCommentsPanel(
                comments: _comments,
                scrollController: _commentScroll,
                controller: _commentController,
                onSend: _sendComment,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveVideoSection extends StatelessWidget {
  const _LiveVideoSection({
    required this.stream,
    required this.reactions,
    required this.isHost,
    required this.pendingRequest,
    required this.authorizedParticipant,
    required this.onRequestParticipation,
    required this.onAuthorizeParticipation,
    this.onEndLive,
  });

  final LiveStream stream;
  final List<ReactionAction> reactions;
  final bool isHost;
  final String? pendingRequest;
  final String? authorizedParticipant;
  final VoidCallback onRequestParticipation;
  final VoidCallback onAuthorizeParticipation;
  final VoidCallback? onEndLive;

  @override
  Widget build(BuildContext context) {
    final hasPending = pendingRequest != null;
    final hasAuthorized = authorizedParticipant != null;
    final waitingForHost = !isHost && hasPending && !hasAuthorized;

    return FunetPublicationCornerAccent(
      style: FunetCornerAccentStyle.liveDirect,
      borderRadius: BorderRadius.zero,
      animateAppear: false,
      child: Stack(
      fit: StackFit.expand,
      children: [
        FunetLivePlayer(
          liveId: stream.id,
          mediaUrl: stream.mediaUrl,
          reactions: reactions,
          isHost: isHost,
          onEndLive: onEndLive,
        ),
        const Positioned(
          top: 4,
          left: 4,
          child: FunetBackIconButton(color: FunetColorRoles.neutralIcon),
        ),
        // REC ● — uniquement pendant le visionnage (pas sur la carte Flow).
        const Positioned(
          top: 10,
          left: 48,
          child: FunetLiveRecordingBadge(),
        ),
        const Positioned(
          top: 44,
          left: 48,
          child: PublicationTypeLabel(
            kind: FunetPublicationKind.live,
            padding: EdgeInsets.zero,
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _ViewerBadge(count: stream.viewerCount),
        ),
        if (isHost && hasPending)
          Positioned(
            top: 56,
            left: 12,
            right: 12,
            child: _HostParticipationBanner(
              requesterName: pendingRequest!,
              onAuthorize: onAuthorizeParticipation,
            ),
          ),
        if (!isHost && !hasPending && !hasAuthorized)
          Positioned(
            top: 56,
            right: 12,
            child: _RequestParticipationButton(onTap: onRequestParticipation),
          ),
        if (waitingForHost)
          Positioned(
            top: 56,
            right: 12,
            child: _WaitingParticipationChip(),
          ),
        if (hasAuthorized)
          Positioned(
            left: 12,
            bottom: 110,
            child: _GuestParticipantVideo(name: authorizedParticipant!),
          ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 100,
          child: _CreatorRow(stream: stream),
        ),
      ],
    ),
    );
  }
}

class _HostParticipationBanner extends StatelessWidget {
  const _HostParticipationBanner({
    required this.requesterName,
    required this.onAuthorize,
  });

  final String requesterName;
  final VoidCallback onAuthorize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: FunetColorRoles.neutralBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$requesterName demande à participer',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          FilledButton(
            onPressed: onAuthorize,
            style: FilledButton.styleFrom(
              backgroundColor: FunetColorRoles.primaryAction,
              foregroundColor: FunetColorRoles.onPrimaryAction,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text(
              'AUTORISER',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestParticipationButton extends StatelessWidget {
  const _RequestParticipationButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: FunetColorRoles.neutralSurfaceStrong,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: FunetColorRoles.secondaryOutline),
          ),
          child: const Text(
            'Demander à participer',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

class _WaitingParticipationChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Demande envoyée…',
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withOpacity(0.85),
        ),
      ),
    );
  }
}

class _GuestParticipantVideo extends StatelessWidget {
  const _GuestParticipantVideo({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 110,
        height: 150,
        decoration: BoxDecoration(
          border: Border.all(
            color: FunetColorRoles.fusionActiveSpeaker,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: FunetColorRoles.fusionActiveSpeaker.withOpacity(0.35),
              blurRadius: 12,
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://picsum.photos/seed/live-guest-$name/400/600',
              fit: BoxFit.cover,
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: const EdgeInsets.all(6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                color: Colors.black.withOpacity(0.55),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FunetIcon(FunetSymbols.mic,
                        size: 12, color: FunetColorRoles.fusionActiveSpeaker),
                    const SizedBox(width: 4),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveIndicator extends StatelessWidget {
  const _LiveIndicator({required this.startedAgo});

  final String startedAgo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFFF3B30),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              startedAgo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerBadge extends StatelessWidget {
  const _ViewerBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count >= 1000
        ? '${(count / 1000).toStringAsFixed(1)}K spectateurs'
        : '$count spectateurs';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: FunetColorRoles.secondaryText,
        ),
      ),
    );
  }
}

class _CreatorRow extends StatelessWidget {
  const _CreatorRow({required this.stream});

  final LiveStream stream;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ProfileNavigation.openUsername(
        context,
        _authorUsername(stream.authorHandle),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: NetworkImage(stream.authorAvatar),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stream.authorHandle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  stream.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _authorUsername(String handle) {
    const map = {
      '@AikoVibe': 'Aiko Vibe',
      '@LucaMotion': 'Luca Motion',
      '@MilaCraft': 'Mila Craft',
      '@NovaPulse': 'NovaPulse',
      '@SkyRift': 'SkyRift',
      '@OceanRae': 'OceanRae',
      '@KaiZen': 'KaiZen',
      '@LunaArc': 'LunaArc',
      '@Billy K.': 'Billy K.',
      '@PixelNova': 'PixelNova',
    };
    return map[handle] ?? handle.replaceFirst('@', '');
  }
}

class _LiveCommentsPanel extends StatelessWidget {
  const _LiveCommentsPanel({
    required this.comments,
    required this.scrollController,
    required this.controller,
    required this.onSend,
  });

  final List<LiveComment> comments;
  final ScrollController scrollController;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Text(
            'Chat en direct',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: FunetColorRoles.secondaryText,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            itemCount: comments.length,
            itemBuilder: (_, index) {
              return _LiveCommentBubble(comment: comments[index]);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          decoration: BoxDecoration(
            color: FunetColors.background,
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.06)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Envoyer un message…',
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.06),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FunetSendButton(
                size: 44,
                onPressed: onSend,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveCommentBubble extends StatelessWidget {
  const _LiveCommentBubble({required this.comment});

  final LiveComment comment;

  @override
  Widget build(BuildContext context) {
    final isMine = comment.isMine;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMine)
            CircleAvatar(
              radius: 12,
              backgroundColor: FunetColorRoles.neutralSurfaceStrong,
              child: Text(
                comment.author.isNotEmpty ? comment.author[0] : '?',
                style:
                    const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          if (!isMine) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMine
                    ? FunetColorRoles.neutralSurfaceStrong
                    : FunetColorRoles.neutralSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMine
                      ? FunetColorRoles.neutralBorder
                      : FunetColorRoles.neutralBorderSubtle,
                ),
              ),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Colors.white.withOpacity(0.92),
                  ),
                  children: [
                    TextSpan(
                      text: '${comment.author}  ',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: isMine
                            ? FunetColorRoles.textPrimary
                            : FunetColorRoles.inactiveIndicator,
                      ),
                    ),
                    TextSpan(text: comment.text),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
