import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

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

  static const _activeYellow = Color(0xFFFFD54F);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.45)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.45, end: 1.45),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.45, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 54,
      ),
    ]).animate(_controller);

    _liftAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.0), weight: 28),
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -10.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -10.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50,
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
                final color = _favorited
                    ? _activeYellow
                    : FunetColors.cyan.withOpacity(0.95);

                return Transform.translate(
                  offset: Offset(0, _liftAnim.value),
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: Icon(
                      _favorited ? Icons.star_rounded : Icons.star_outline_rounded,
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
