import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_reaction_bindings.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/flow/presentation/widgets/flow_live_reaction_bar.dart';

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

  LiveStream get stream => widget.stream;

  @override
  void initState() {
    super.initState();
    ContextEngine.instance.updateContext(
      watchingLiveId: stream.id,
      watchingLiveTitle: stream.title,
    );
    _comments = List.of(LiveMockData.commentsFor(stream.id));
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollComments());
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

  @override
  Widget build(BuildContext context) {
    final target = FunetContentTarget.fromLiveStream(stream);
    final reactions = FunetReactionBindings.forTarget(
      context,
      target,
      likeLabel: stream.likeLabel,
      commentLabel: '${_comments.length}',
    );

    return Scaffold(
      backgroundColor: FunetColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: _LiveVideoSection(stream: stream, reactions: reactions),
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
  });

  final LiveStream stream;
  final List<ReactionAction> reactions;

  @override
  Widget build(BuildContext context) {
    return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(stream.mediaUrl, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.35),
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
          Positioned(
            top: 4,
            left: 4,
            child: FunetBackIconButton(color: FunetColors.cyan),
          ),
          Positioned(
            top: 12,
            left: 48,
            child: _LiveIndicator(startedAgo: stream.startedAgoLabel),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: _ViewerBadge(count: stream.viewerCount),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 52,
            child: _CreatorRow(stream: stream),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FlowLiveReactionBar(actions: reactions),
          ),
        ],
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
          color: FunetColors.cyan.withOpacity(0.95),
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
              color: FunetColors.cyan.withOpacity(0.95),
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
              GestureDetector(
                onTap: onSend,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: FunetColors.cyan.withOpacity(0.22),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FunetColors.cyan.withOpacity(0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.send_rounded,
                    color: FunetColors.cyan,
                    size: 20,
                  ),
                ),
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
              backgroundColor: Colors.white.withOpacity(0.12),
              child: Text(
                comment.author.isNotEmpty ? comment.author[0] : '?',
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          if (!isMine) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isMine
                    ? FunetColors.cyan.withOpacity(0.14)
                    : Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMine
                      ? FunetColors.cyan.withOpacity(0.25)
                      : Colors.white.withOpacity(0.06),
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
                            ? FunetColors.cyan
                            : Colors.white.withOpacity(0.85),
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
