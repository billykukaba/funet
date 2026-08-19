import 'package:flutter/material.dart';
import 'package:funet/core/interactions/follow_notification_preference.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Cloche circulaire d’abonnement — animation one-shot à l’apparition.
class FunetNotificationBellButton extends StatefulWidget {
  const FunetNotificationBellButton({
    super.key,
    required this.preference,
    required this.onPressed,
    this.compact = false,
    this.playAppearAnimation = false,
    this.onAppearAnimationCompleted,
  });

  final FollowNotificationPreference preference;
  final VoidCallback? onPressed;
  final bool compact;

  /// Déclenche fondu + oscillation + rebond une seule fois.
  final bool playAppearAnimation;
  final VoidCallback? onAppearAnimationCompleted;

  @override
  State<FunetNotificationBellButton> createState() =>
      _FunetNotificationBellButtonState();
}

class _FunetNotificationBellButtonState
    extends State<FunetNotificationBellButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _angle;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _angle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -0.21), weight: 18),
      TweenSequenceItem(tween: Tween(begin: -0.21, end: 0.21), weight: 22),
      TweenSequenceItem(tween: Tween(begin: 0.21, end: -0.12), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.12, end: 0.12), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.12, end: 0), weight: 20),
    ]).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.08), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.playAppearAnimation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _playIfNeeded());
    } else {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant FunetNotificationBellButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playAppearAnimation && !oldWidget.playAppearAnimation) {
      _playIfNeeded();
    }
  }

  void _playIfNeeded() {
    if (!mounted) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.value = 1;
      widget.onAppearAnimationCompleted?.call();
      return;
    }
    _controller.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      widget.onAppearAnimationCompleted?.call();
    });
  }

  @override
  void dispose() {
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  IconData get _icon => switch (widget.preference) {
        FollowNotificationPreference.all => FunetSymbols.notificationsActive,
        FollowNotificationPreference.personalized => FunetSymbols.notifications,
        FollowNotificationPreference.none => FunetSymbols.notificationsOff,
      };

  Color get _iconColor => switch (widget.preference) {
        FollowNotificationPreference.all => FunetColorRoles.textPrimary,
        FollowNotificationPreference.personalized =>
          FunetColorRoles.iconSecondary,
        FollowNotificationPreference.none => FunetColorRoles.textMuted,
      };

  double get _size => widget.compact ? 36.0 : 44.0;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Semantics(
      button: true,
      label: 'Gérer les notifications. ${widget.preference.semanticsLabel}',
      child: FunetPressable(
        onTap: widget.onPressed,
        enabled: widget.onPressed != null,
        scale: FunetMotion.microPressScale,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final opacity = () {
              if (!widget.playAppearAnimation && _controller.value >= 1) {
                return 1.0;
              }
              if (reduceMotion) {
                return Curves.easeOut.transform(_controller.value);
              }
              return _fade.value.clamp(0.0, 1.0);
            }();
            final angle = reduceMotion ? 0.0 : _angle.value;
            final scale =
                reduceMotion ? (0.96 + 0.04 * _controller.value) : _scale.value;

            return Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: angle,
                child: Transform.scale(
                  scale: scale,
                  child: child,
                ),
              ),
            );
          },
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: FunetColorRoles.surfaceElevated,
              border: Border.all(
                color: FunetColorRoles.neutralBorder,
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                FunetIcon(
                  _icon,
                  size: widget.compact ? 18 : 20,
                  color: _iconColor,
                  filled: widget.preference == FollowNotificationPreference.all,
                  weight: 500,
                ),
                if (widget.preference == FollowNotificationPreference.all)
                  Positioned(
                    right: widget.compact ? 7 : 8,
                    top: widget.compact ? 7 : 8,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: FunetColorRoles.activeIndicator,
                      ),
                    ),
                  ),
                if (widget.preference ==
                    FollowNotificationPreference.personalized)
                  Positioned(
                    right: widget.compact ? 8 : 9,
                    top: widget.compact ? 8 : 9,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            FunetColorRoles.activeIndicator.withOpacity(0.85),
                        border: Border.all(
                          color: FunetColorRoles.surfaceElevated,
                          width: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
