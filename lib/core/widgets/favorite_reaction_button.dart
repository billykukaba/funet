import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Discovert-only favorite star with premium tap animation.
class FavoriteReactionButton extends StatefulWidget {
  const FavoriteReactionButton({
    super.key,
    required this.size,
    this.label,
    this.compact = false,
    this.onFavorited,
  });

  final double size;
  final String? label;
  final bool compact;
  final VoidCallback? onFavorited;

  @override
  State<FavoriteReactionButton> createState() => _FavoriteReactionButtonState();
}

class _FavoriteReactionButtonState extends State<FavoriteReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _liftAnim;
  bool _favorited = false;

  static const _activeYellow = FunetColors.favoriteGold;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FunetMotion.medium,
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.22)
            .chain(CurveTween(curve: FunetMotion.emphasized)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.22, end: 1.0)
            .chain(CurveTween(curve: FunetMotion.decelerate)),
        weight: 60,
      ),
    ]).animate(_controller);

    _liftAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -3.0)
            .chain(CurveTween(curve: FunetMotion.emphasized)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -3.0, end: 0.0)
            .chain(CurveTween(curve: FunetMotion.decelerate)),
        weight: 60,
      ),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap() {
    setState(() => _favorited = !_favorited);
    _controller.forward(from: 0);
    widget.onFavorited?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final color = _favorited ? _activeYellow : FunetColors.white;

                return Transform.translate(
                  offset: Offset(0, _liftAnim.value),
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: FunetIcon(
                      FunetSymbols.star,
                      filled: _favorited,
                      size: widget.size * 0.52,
                      color: color,
                    ),
                  ),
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
}
