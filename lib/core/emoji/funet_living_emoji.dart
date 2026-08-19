import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/emoji/funet_emoji_model.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:rive/rive.dart';

/// Emoji premium vivant — Rive si asset présent, sinon glyph Unicode animé.
class FunetLivingEmoji extends StatefulWidget {
  const FunetLivingEmoji({
    super.key,
    required this.emoji,
    this.size = 48,
    this.isActive = false,
    this.onTap,
    this.playOnAppear = true,
  });

  final FunetEmojiModel emoji;
  final double size;
  final bool isActive;
  final VoidCallback? onTap;
  final bool playOnAppear;

  @override
  State<FunetLivingEmoji> createState() => _FunetLivingEmojiState();
}

class _FunetLivingEmojiState extends State<FunetLivingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool? _riveAvailable;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.playOnAppear) {
      _pulse.repeat(reverse: true);
    }
    _probeRive();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // reduce-motion peut être lu ici en sécurité.
    if (FunetMotion.reduce(context)) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating && widget.playOnAppear) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant FunetLivingEmoji oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emoji.id != widget.emoji.id) {
      _riveAvailable = null;
      _probeRive();
    }
  }

  Future<void> _probeRive() async {
    if (!widget.emoji.hasRive) {
      if (mounted) setState(() => _riveAvailable = false);
      return;
    }
    try {
      await rootBundle.load(widget.emoji.rivePath!);
      if (mounted) setState(() => _riveAvailable = true);
    } catch (_) {
      if (mounted) setState(() => _riveAvailable = false);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _handleTap() {
    funetHapticLight();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final activeBoost = widget.isActive ? 1.08 : 1.0;

    return GestureDetector(
      onTap: widget.onTap == null ? null : _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final breath = reduce
              ? 1.0
              : 1.0 + ((_pulse.value - 0.5) * 0.06);
          return Transform.scale(
            scale: breath * activeBoost,
            child: child,
          );
        },
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: _buildFace(reduce),
        ),
      ),
    );
  }

  Widget _buildFace(bool reduce) {
    if (_riveAvailable == true && widget.emoji.hasRive) {
      return RiveAnimation.asset(
        widget.emoji.rivePath!,
        fit: BoxFit.contain,
        stateMachines: [
          if (widget.emoji.stateMachine != null) widget.emoji.stateMachine!,
        ],
        placeHolder: _GlyphFallback(
          glyph: widget.emoji.glyph,
          size: widget.size,
        ),
      );
    }

    // Chargement probe / pas de Rive → glyph animé.
    return _GlyphFallback(
      glyph: widget.emoji.glyph,
      size: widget.size,
      shimmer: _riveAvailable == null && widget.emoji.hasRive && !reduce,
    );
  }
}

class _GlyphFallback extends StatelessWidget {
  const _GlyphFallback({
    required this.glyph,
    required this.size,
    this.shimmer = false,
  });

  final String glyph;
  final double size;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (shimmer)
            SizedBox(
              width: size * 0.35,
              height: size * 0.35,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: FunetColorRoles.activeIndicator.withOpacity(0.35),
              ),
            ),
          Text(
            glyph,
            style: TextStyle(
              fontSize: size * 0.72,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Haptic léger sans dépendre du module haptics (évite import circulaire).
void funetHapticLight() {
  HapticFeedback.lightImpact();
}
