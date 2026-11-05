import 'package:flutter/material.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// ============================================================
/// FUNET — CHAT — STATUS FULLSCREEN
/// ============================================================
///
/// Orchestration affichage / navigation uniquement.
/// Réutilise [StatusStateRepository], commentaires et partage FUNET.
/// ============================================================
class FunetStatusFullscreenPage extends StatefulWidget {
  const FunetStatusFullscreenPage({
    super.key,
    required this.stories,
    this.initialIndex = 0,
    this.onStoryViewed,
  });

  final List<StoryItem> stories;
  final int initialIndex;
  final ValueChanged<StoryItem>? onStoryViewed;

  /// Seuil distance (px) pour fermer via swipe vertical.
  static const double verticalExitThreshold = 140;

  static const emojis = [
    '❤️',
    '😂',
    '😍',
    '😮',
    '😢',
    '🔥',
    '👍',
    '👏',
  ];

  @override
  State<FunetStatusFullscreenPage> createState() =>
      _FunetStatusFullscreenPageState();
}

class _FunetStatusFullscreenPageState
    extends State<FunetStatusFullscreenPage> {
  late final PageController _pageController;
  late int _currentIndex;

  double _verticalDragDistance = 0;

  /// Fallback local (statuts hors repository, ex. tests).
  final Map<String, String> _localReactions = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = _safeIndex(widget.initialIndex);
    _pageController = PageController(initialPage: _currentIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) => _notifyViewed());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _safeIndex(int raw) {
    if (widget.stories.isEmpty) return 0;
    return raw.clamp(0, widget.stories.length - 1);
  }

  StoryItem get _story => widget.stories[_safeIndex(_currentIndex)];

  void _notifyViewed() {
    if (widget.stories.isEmpty) return;
    widget.onStoryViewed?.call(_story);
  }

  void _closeFullscreen() {
    FunetBackNavigation.pop(context);
  }

  FunetContentTarget _targetFor(StoryItem story) => FunetContentTarget(
        id: story.id,
        title: story.caption,
        kind: FunetContentKind.publication,
        subtitle: story.author,
        mediaUrl: story.imageUrl,
      );

  String? _reactionFor(StoryItem story) {
    return StatusStateRepository.instance.emojiReactionFor(story.id) ??
        _localReactions[story.id];
  }

  Future<void> _chooseReaction() async {
    final emoji = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 16,
              children: FunetStatusFullscreenPage.emojis.map((e) {
                return GestureDetector(
                  onTap: () => Navigator.of(context).pop(e),
                  child: Text(e, style: const TextStyle(fontSize: 30)),
                );
              }).toList(),
            ),
          ),
        );
      },
    );

    if (!mounted || emoji == null) return;

    final story = _story;
    StatusStateRepository.instance.reactWithEmoji(story.id, emoji);
    setState(() => _localReactions[story.id] = emoji);
  }

  void _openComments() {
    FunetInteractions.openComments(context, _targetFor(_story));
  }

  void _shareStatus() {
    FunetInteractions.openShare(context, _targetFor(_story));
  }

  /// Drag vertical sur la page (arena vs PageView horizontal).
  void _onVerticalDragStart(DragStartDetails details) {
    _verticalDragDistance = 0;
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    _verticalDragDistance += details.primaryDelta ?? 0;
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_verticalDragDistance.abs() >=
        FunetStatusFullscreenPage.verticalExitThreshold) {
      _closeFullscreen();
    }
    _verticalDragDistance = 0;
  }

  Widget _buildTopActions() {
    final story = _story;
    final currentReaction = _reactionFor(story);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Retour',
              onPressed: _closeFullscreen,
              icon: const FunetIcon(
                FunetSymbols.arrowBack,
                color: Colors.white,
              ),
            ),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white24,
              backgroundImage: NetworkImage(story.avatarUrl),
              onBackgroundImageError: (_, __) {},
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                story.author,
                key: const ValueKey('status-viewer-author'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            _StatusActionButton(
              onTap: _chooseReaction,
              child: currentReaction != null
                  ? Text(
                      currentReaction,
                      style: const TextStyle(fontSize: 22),
                    )
                  : const Icon(
                      Icons.favorite_border_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
            ),
            const SizedBox(width: 4),
            _StatusActionButton(
              onTap: _openComments,
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 4),
            _StatusActionButton(
              onTap: _shareStatus,
              child: const Icon(
                Icons.send_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: IconButton(
            onPressed: _closeFullscreen,
            icon: const FunetIcon(FunetSymbols.arrowBack, color: Colors.white),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.horizontal,
            itemCount: widget.stories.length,
            physics: const BouncingScrollPhysics(
              parent: PageScrollPhysics(),
            ),
            onPageChanged: (index) {
              setState(() => _currentIndex = _safeIndex(index));
              _notifyViewed();
            },
            itemBuilder: (context, index) {
              final item = widget.stories[index];
              return KeyedSubtree(
                key: ValueKey('status-page-${item.id}'),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: _onVerticalDragStart,
                  onVerticalDragUpdate: _onVerticalDragUpdate,
                  onVerticalDragEnd: _onVerticalDragEnd,
                  child: _StatusPhotoPage(story: item),
                ),
              );
            },
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Color(0x99000000),
                    Color(0x00000000),
                  ],
                ),
              ),
              child: SizedBox.expand(),
            ),
          ),
          // Positioned : la barre haute ne doit pas absorber les swipes.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopActions(),
          ),
        ],
      ),
    );
  }
}

class _StatusPhotoPage extends StatelessWidget {
  const _StatusPhotoPage({required this.story});

  final StoryItem story;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: FunetColors.background,
      child: Image.network(
        story.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => const Center(
          child: FunetIcon(
            FunetSymbols.image,
            color: Colors.white54,
            size: 48,
          ),
        ),
      ),
    );
  }
}

class _StatusActionButton extends StatelessWidget {
  const _StatusActionButton({
    required this.child,
    required this.onTap,
  });

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: child),
        ),
      ),
    );
  }
}
