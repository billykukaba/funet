import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

class StoryViewerPage extends StatefulWidget {
  const StoryViewerPage({
    super.key,
    required this.stories,
    this.initialIndex = 0,
  });

  final List<StoryItem> stories;
  final int initialIndex;

  static void open(
    BuildContext context, {
    required List<StoryItem> stories,
    int initialIndex = 0,
  }) {
    openFunetFullscreen(
      context,
      StoryViewerPage(stories: stories, initialIndex: initialIndex),
    );
  }

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage> {
  late final PageController _pageController;
  late int _index;
  final _commentController = TextEditingController();
  Timer? _holdTimer;
  String? _selectedEmoji;

  static const _emojis = ['❤️', '🔥', '😂', '😮', '😍', '😢', '👏', '💯'];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _commentController.dispose();
    _holdTimer?.cancel();
    super.dispose();
  }

  StoryItem get _story => widget.stories[_index];

  void _onLikeHoldStart() {
    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(seconds: 1), () {
      _showEmojiPicker();
    });
  }

  void _onLikeHoldEnd() {
    _holdTimer?.cancel();
  }

  void _showEmojiPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF141418),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: _emojis.map((e) {
            return GestureDetector(
              onTap: () {
                setState(() => _selectedEmoji = e);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Réaction $e envoyée'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text(e, style: const TextStyle(fontSize: 32)),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    _commentController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Commentaire envoyé à ${_story.author}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: FunetColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: widget.stories.length,
            itemBuilder: (_, i) {
              final story = widget.stories[i];
              return Image.network(story.imageUrl, fit: BoxFit.cover);
            },
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.transparent,
                  Colors.black.withOpacity(0.75),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => FunetBackNavigation.pop(context),
                        icon: const FunetIcon(FunetSymbols.close),
                        color: Colors.white,
                      ),
                      CircleAvatar(
                        backgroundImage: NetworkImage(_story.avatarUrl),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _story.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (_selectedEmoji != null)
                        Text(_selectedEmoji!, style: const TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _TopReaction(
                        icon: FunetSymbols.favorite,
                        label: 'Like',
                        onHoldStart: _onLikeHoldStart,
                        onHoldEnd: _onLikeHoldEnd,
                      ),
                      const _TopReaction(icon: FunetSymbols.share, label: 'Share'),
                      const _TopReaction(icon: FunetSymbols.bookmark, label: 'Save'),
                      const _TopReaction(icon: FunetSymbols.moreHoriz, label: 'More'),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Text(
                    _story.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.35),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    0,
                    12,
                    14 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Comment this status',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.45),
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.12),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(28),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _sendComment,
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: FunetColorRoles.primaryAction,
                            shape: BoxShape.circle,
                          ),
                          child: const FunetIcon(
                            FunetSymbols.send,
                            color: FunetColorRoles.onPrimaryAction,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopReaction extends StatelessWidget {
  const _TopReaction({
    required this.icon,
    required this.label,
    this.onHoldStart,
    this.onHoldEnd,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: onHoldStart != null ? (_) => onHoldStart!() : null,
      onTapUp: onHoldEnd != null ? (_) => onHoldEnd!() : null,
      onTapCancel: onHoldEnd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetIcon(icon, size: 18, color: FunetColorRoles.neutralIcon),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
