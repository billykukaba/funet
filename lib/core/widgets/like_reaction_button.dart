import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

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
      duration: const Duration(milliseconds: 240),
    );
    final contentId = widget.contentId;
    if (contentId != null) {
      _liked =
          LocalIntegrityRepository.instance.isLikedBy(widget.userId, contentId);
    }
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
    if (contentId != null) {
      final nextLiked = !_liked;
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
        _controller.forward(from: 0);
        return;
      }
      setState(() {
        _liked = LocalIntegrityRepository.instance
            .isLikedBy(widget.userId, contentId);
      });
    } else {
      setState(() => _liked = !_liked);
    }
    _controller.forward(from: 0);
    widget.onLiked?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onHoldLikers != null ? _onTapDown : null,
      onTapUp: (_) => widget.onHoldLikers != null ? _onTapEnd() : _toggleLike(),
      onTapCancel: () {
        _holdTimer?.cancel();
        if (!_holdTriggered && widget.onHoldLikers == null) return;
      },
      onTap: widget.onHoldLikers == null ? _toggleLike : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = _controller.value;
                final grow = Curves.easeOut.transform(
                  (t / 0.18).clamp(0.0, 1.0),
                );
                final explode = Curves.easeIn.transform(
                  ((t - 0.18) / 0.22).clamp(0.0, 1.0),
                );
                final settle = Curves.easeOut.transform(
                  ((t - 0.72) / 0.28).clamp(0.0, 1.0),
                );

                var scale = 1.0;
                if (t < 0.18) {
                  scale = 1.0 + grow * 0.55;
                } else if (t < 0.4) {
                  scale = 1.55 - explode * 0.65;
                } else {
                  scale = 0.9 + settle * 0.1;
                }

                final heartColor = _liked
                    ? FunetColorRoles.likeActive
                    : (widget.inactiveColor ?? FunetColorRoles.reactionIcon);

                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    ..._buildParticles(t),
                    Transform.scale(
                      scale: scale,
                      child: FunetIcon(
                        FunetSymbols.favorite,
                        filled: _liked,
                        size: widget.size * 0.5,
                        color: heartColor,
                      ),
                    ),
                  ],
                );
              },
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
                color: Colors.white.withOpacity(0.72),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildParticles(double t) {
    if (t < 0.22 || t > 0.82) return const [];

    final progress = ((t - 0.22) / 0.6).clamp(0.0, 1.0);
    final opacity = (1 - progress).clamp(0.0, 1.0);
    const angles = [0.0, 0.9, 1.8, 2.6, 3.4, 4.2, 5.0];

    return [
      for (final a in angles)
        Transform.translate(
          offset: Offset(
            math.cos(a) * widget.size * 0.55 * progress,
            math.sin(a) * widget.size * 0.55 * progress,
          ),
          child: Opacity(
            opacity: opacity,
            child: FunetIcon(
              FunetSymbols.favorite,
              filled: true,
              size: 8 + (1 - progress) * 4,
              color: const Color(0xFFFF3B5C).withOpacity(0.9),
            ),
          ),
        ),
    ];
  }
}
