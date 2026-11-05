import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';

class LikeReactionButton extends StatefulWidget {
  const LikeReactionButton({
    super.key,
    required this.size,
    this.label,
    this.compact = false,
    this.onLiked,
    this.onHoldLikers,
    this.inactiveColor,
    this.contentId,
    this.userId = 'local-user',
    this.liked,
    this.iconSize,
    this.iconAlignment = Alignment.center,
    this.iconBuilder,
  });

  final double size;
  final String? label;
  final bool compact;
  final VoidCallback? onLiked;
  final VoidCallback? onHoldLikers;

  /// Couleur du cœur non liké (défaut : blanc).
  final Color? inactiveColor;

  /// Si fourni, l’intention passe par [LocalIntegrityRepository] (pas de setLikes).
  final String? contentId;
  final String userId;

  /// État contrôlé optionnel ; sinon toggle local.
  final bool? liked;

  /// Taille du cœur. Défaut : 24 px dans une cible de 46 px.
  final double? iconSize;

  /// Place le cœur dans la cible. Défaut : centré.
  final Alignment iconAlignment;

  /// Remplace le cœur par un dessin fourni. Défaut : glyphe FUNET.
  final Widget Function(bool liked, Color color, double size)? iconBuilder;

  @override
  State<LikeReactionButton> createState() => _LikeReactionButtonState();
}

class _LikeReactionButtonState extends State<LikeReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _holdTimer;
  bool _liked = false;
  bool _holdTriggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _liked = _resolveInitialLiked();
  }

  @override
  void didUpdateWidget(covariant LikeReactionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.liked != null && widget.liked != _liked) {
      setState(() => _liked = widget.liked!);
    }
  }

  bool _resolveInitialLiked() {
    if (widget.liked != null) return widget.liked!;
    final contentId = widget.contentId;
    if (contentId != null) {
      return LocalIntegrityRepository.instance
          .isLikedBy(widget.userId, contentId);
    }
    return false;
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _holdTriggered = false;
    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(seconds: 2), () {
      _holdTriggered = true;
      widget.onHoldLikers?.call();
    });
  }

  void _onTapEnd() {
    _holdTimer?.cancel();
    if (!_holdTriggered) {
      _toggleLike();
    }
  }

  Future<void> _toggleLike() async {
    final contentId = widget.contentId;
    final nextLiked = !_liked;

    if (contentId != null) {
      final result = await LocalIntegrityRepository.instance.intendLike(
        userId: widget.userId,
        contentId: contentId,
        like: nextLiked,
      );
      if (!mounted) return;
      if (!result.accepted) {
        setState(() {
          _liked = LocalIntegrityRepository.instance
              .isLikedBy(widget.userId, contentId);
        });
        return;
      }
      setState(() {
        _liked = LocalIntegrityRepository.instance
            .isLikedBy(widget.userId, contentId);
      });
    } else if (widget.liked == null) {
      setState(() => _liked = nextLiked);
    } else {
      // Contrôlé par le parent — on anime selon l’intention, l’état suit [liked].
      setState(() => _liked = nextLiked);
    }

    if (!mounted) return;
    if (_liked) {
      if (FunetMotion.reduce(context)) {
        _controller.value = 0;
      } else {
        _controller.forward(from: 0);
      }
    } else {
      _controller.value = 0;
    }
    widget.onLiked?.call();
  }

  double _scaleFor(double t) {
    // Impulsion 1 → 1,2 → 1, courbe ease-out.
    if (t <= 0) return 1.0;
    if (t < 0.42) {
      final grow = Curves.easeOutCubic.transform(t / 0.42);
      return 1.0 + grow * 0.2;
    }
    final settle =
        Curves.easeOutCubic.transform(((t - 0.42) / 0.58).clamp(0.0, 1.0));
    return 1.2 - settle * 0.2;
  }

  @override
  Widget build(BuildContext context) {
    final useHold = widget.onHoldLikers != null;
    final inactive = widget.inactiveColor ?? FunetColorRoles.reactionIcon;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: useHold ? _onTapDown : null,
      onTapUp: useHold ? (_) => _onTapEnd() : null,
      onTapCancel: () => _holdTimer?.cancel(),
      onTap: useHold ? null : _toggleLike,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: Align(
              alignment: widget.iconAlignment,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final scale = _liked ? _scaleFor(_controller.value) : 1.0;
                  final heartColor =
                      _liked ? FunetColorRoles.likeActive : inactive;
                  final glyph = widget.iconSize ??
                      FunetReactionGlyphTokens.iconSizeInCircle(widget.size);

                  final built = widget.iconBuilder?.call(
                    _liked,
                    heartColor,
                    glyph,
                  );
                  return Transform.scale(
                    scale: scale,
                    child: built ??
                        FunetReactionGlyph(
                          kind: FunetReactionGlyphKind.like,
                          size: glyph,
                          active: _liked,
                          color: heartColor,
                        ),
                  );
                },
              ),
            ),
          ),
          if (!widget.compact && widget.label != null) ...[
            const SizedBox(height: 3),
            Text(
              widget.label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
