import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/interactions/follow_notification_preference.dart';
import 'package:funet/core/theme/funet_celebration.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Bouton « S'abonner » / « Abonné » — célébration premium + conteneur unique.
class FunetFollowButton extends StatefulWidget {
  const FunetFollowButton({
    super.key,
    required this.following,
    required this.onPressed,
    this.expanded = false,
    this.compact = false,
    this.notificationPreference,
    this.onBellPressed,
    this.playBellAnimation = false,
    this.onBellAnimationCompleted,
  });

  final bool following;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;

  /// Si fourni avec [onBellPressed], cloche intégrée dans le même conteneur.
  final FollowNotificationPreference? notificationPreference;
  final VoidCallback? onBellPressed;
  final bool playBellAnimation;
  final VoidCallback? onBellAnimationCompleted;

  @override
  State<FunetFollowButton> createState() => _FunetFollowButtonState();
}

class _FunetFollowButtonState extends State<FunetFollowButton>
    with TickerProviderStateMixin {
  late final AnimationController _celebrate;
  late final AnimationController _bell;
  late final AnimationController _label;
  List<FunetParticleSpec> _particles = const [];
  var _showFollowingVisual = false;
  Timer? _bellDelay;

  double get _height => widget.compact ? 36.0 : 44.0;

  bool get _integratedBell =>
      widget.following &&
      widget.notificationPreference != null &&
      widget.onBellPressed != null;

  @override
  void initState() {
    super.initState();
    _showFollowingVisual = widget.following;
    _celebrate = AnimationController(
      vsync: this,
      duration: FunetCelebration.follow,
    );
    _bell = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _label = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: widget.following ? 1 : 0,
    );
    _celebrate.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _particles = const []);
      }
    });
    if (widget.playBellAnimation && widget.following) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ringBell());
    } else if (widget.following) {
      _bell.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant FunetFollowButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.following && !oldWidget.following) {
      _onBecameFollowing();
    } else if (!widget.following && oldWidget.following) {
      _onUnfollowed();
    } else if (widget.playBellAnimation && !oldWidget.playBellAnimation) {
      _ringBell();
    }
  }

  void _onBecameFollowing() {
    final reduce = FunetMotion.reduce(context);
    _celebrate.duration = FunetCelebration.durationFor(
      context,
      FunetCelebrationSignature.follow,
    );
    setState(() {
      _showFollowingVisual = true;
      _particles = reduce
          ? const []
          : FunetCelebration.particlesFor(
              FunetCelebrationSignature.follow,
              reduce: false,
              seed: DateTime.now().microsecondsSinceEpoch & 0xffff,
            );
    });
    _label.forward(from: 0);
    if (reduce) {
      _celebrate.value = 1;
      _bell.value = 1;
      widget.onBellAnimationCompleted?.call();
    } else {
      _celebrate.forward(from: 0);
      _bellDelay?.cancel();
      _bellDelay = Timer(const Duration(milliseconds: 220), () {
        if (mounted && widget.following) _ringBell();
      });
    }
  }

  void _onUnfollowed() {
    _bellDelay?.cancel();
    _bellDelay = null;
    setState(() {
      _showFollowingVisual = false;
      _particles = const [];
    });
    _label.reverse();
    _celebrate.stop();
    _celebrate.value = 0;
    _bell.value = 0;
  }

  void _ringBell() {
    if (!mounted) return;
    if (FunetMotion.reduce(context)) {
      _bell.value = 1;
      widget.onBellAnimationCompleted?.call();
      return;
    }
    _bell.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      widget.onBellAnimationCompleted?.call();
    });
  }

  @override
  void dispose() {
    _bellDelay?.cancel();
    _celebrate.dispose();
    _bell.dispose();
    _label.dispose();
    super.dispose();
  }

  IconData get _bellIcon {
    final pref =
        widget.notificationPreference ?? FollowNotificationPreference.all;
    return switch (pref) {
      FollowNotificationPreference.all => FunetSymbols.notificationsActive,
      FollowNotificationPreference.personalized => FunetSymbols.notifications,
      FollowNotificationPreference.none => FunetSymbols.notificationsOff,
    };
  }

  Color get _bellColor {
    final pref =
        widget.notificationPreference ?? FollowNotificationPreference.all;
    return switch (pref) {
      FollowNotificationPreference.all => FunetColorRoles.textPrimary,
      FollowNotificationPreference.personalized =>
        FunetColorRoles.iconSecondary,
      FollowNotificationPreference.none => FunetColorRoles.textMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final following = _showFollowingVisual;
    final semantics =
        following ? 'Abonné à cet utilisateur' : "S'abonner à cet utilisateur";
    final burstExtent = widget.expanded ? 220.0 : 160.0;

    final child = Semantics(
      button: true,
      label: semantics,
      child: AnimatedBuilder(
        animation: Listenable.merge([_celebrate, _label, _bell]),
        builder: (context, _) {
          final reduce = FunetMotion.reduce(context);
          final celebrateT = _celebrate.value;
          final scale = (!reduce && celebrateT > 0 && celebrateT < 1)
              ? (1.0 +
                  (FunetCelebration.followPeakScale - 1.0) *
                      Curves.easeOutCubic.transform(
                        (celebrateT < 0.3
                                ? celebrateT / 0.3
                                : 1.0 - (celebrateT - 0.3) / 0.7)
                            .clamp(0.0, 1.0),
                      ))
              : 1.0;
          final particleT = (!reduce && _particles.isNotEmpty)
              ? ((celebrateT - 0.08) / 0.75).clamp(0.0, 1.0)
              : 0.0;

          return Transform.scale(
            scale: scale,
            child: SizedBox(
              height: _height,
              width: widget.expanded ? double.infinity : null,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (particleT > 0)
                    OverflowBox(
                      maxWidth: burstExtent,
                      maxHeight: _height * 2.8,
                      minWidth: 0,
                      minHeight: 0,
                      alignment: Alignment.center,
                      child: FunetCelebrationLayer(
                        progress: particleT,
                        particles: _particles,
                        extent: burstExtent,
                      ),
                    ),
                  AnimatedContainer(
                    duration: FunetMotion.duration(context, FunetMotion.press),
                    curve: Curves.easeOutCubic,
                    height: _height,
                    width: widget.expanded ? double.infinity : null,
                    padding: EdgeInsets.symmetric(
                      horizontal:
                          widget.compact ? FunetSpacing.m : FunetSpacing.l,
                    ),
                    decoration: BoxDecoration(
                      color: following
                          ? Colors.transparent
                          : FunetColorRoles.secondaryAction,
                      borderRadius: FunetRadius.buttonBorder,
                      border: following
                          ? Border.all(
                              color: FunetColorRoles.secondaryOutline,
                              width: 1.2,
                            )
                          : null,
                      boxShadow: following ? null : FunetShadows.whiteButton,
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: widget.expanded
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.expanded)
                          Flexible(
                            child: FunetPressable(
                              onTap: widget.onPressed,
                              enabled: widget.onPressed != null,
                              scale: FunetMotion.pressScale,
                              child: Align(
                                alignment: Alignment.center,
                                child: _buildLabelCrossfade(following),
                              ),
                            ),
                          )
                        else
                          FunetPressable(
                            onTap: widget.onPressed,
                            enabled: widget.onPressed != null,
                            scale: FunetMotion.pressScale,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: _buildLabelCrossfade(following),
                            ),
                          ),
                        if (_integratedBell) ...[
                          SizedBox(width: widget.compact ? 6 : 8),
                          _buildInlineBell(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (widget.expanded) {
      return SizedBox(width: double.infinity, child: child);
    }
    return child;
  }

  Widget _buildLabelCrossfade(bool following) {
    final style = TextStyle(
      color: following
          ? FunetColorRoles.textPrimary
          : FunetColorRoles.onSecondaryAction,
      fontWeight: FontWeight.w600,
      fontSize: widget.compact ? 13 : 14,
      letterSpacing: 0.1,
    );
    final t = _label.value;
    // Crossfade + léger slide — un seul libellé reçoit les taps.
    return ClipRect(
      child: SizedBox(
        height: widget.compact ? 18 : 20,
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              ignoring: t > 0.45,
              child: Opacity(
                opacity: (1.0 - t).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, -6 * t),
                  child: Text(
                    "S'abonner",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: style.copyWith(
                      color: FunetColorRoles.onSecondaryAction,
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: t < 0.55,
              child: Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 6 * (1 - t)),
                  child: Text(
                    'Abonné',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: style,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineBell() {
    final reduce = FunetMotion.reduce(context);
    final angle = reduce
        ? 0.0
        : TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 0, end: -0.18), weight: 18),
            TweenSequenceItem(tween: Tween(begin: -0.18, end: 0.18), weight: 22),
            TweenSequenceItem(tween: Tween(begin: 0.18, end: -0.1), weight: 20),
            TweenSequenceItem(tween: Tween(begin: -0.1, end: 0.1), weight: 20),
            TweenSequenceItem(tween: Tween(begin: 0.1, end: 0), weight: 20),
          ]).evaluate(_bell);
    final bellScale = reduce
        ? 1.0
        : TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 0.85, end: 1.08), weight: 40),
            TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 60),
          ]).evaluate(_bell);
    final opacity = reduce ? 1.0 : Curves.easeOut.transform(_bell.value.clamp(0.0, 1.0));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onBellPressed,
      child: Semantics(
        button: true,
        label:
            'Gérer les notifications. ${widget.notificationPreference?.semanticsLabel ?? ''}',
        child: Opacity(
          opacity: opacity,
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scale: bellScale,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: FunetIcon(
                  _bellIcon,
                  size: widget.compact ? 16 : 18,
                  color: _bellColor,
                  filled: widget.notificationPreference ==
                      FollowNotificationPreference.all,
                  weight: 500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton Message — outline blanc, paire visuelle avec [FunetFollowButton].
class FunetMessageButton extends StatelessWidget {
  const FunetMessageButton({
    super.key,
    required this.onPressed,
    this.expanded = false,
    this.compact = false,
    this.icon,
  });

  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;
  final Widget? icon;

  double get _height => compact ? 36.0 : 44.0;

  @override
  Widget build(BuildContext context) {
    final child = FunetPressable(
      onTap: onPressed,
      enabled: onPressed != null,
      scale: FunetMotion.pressScale,
      child: AnimatedContainer(
        duration: FunetMotion.duration(context, FunetMotion.press),
        height: _height,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? FunetSpacing.m : FunetSpacing.l,
        ),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: FunetRadius.buttonBorder,
          border: Border.all(
            color: FunetColorRoles.secondaryOutline,
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: FunetSpacing.s),
            ],
            Text(
              'Message',
              style: TextStyle(
                color: FunetColorRoles.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: compact ? 13 : 14,
              ),
            ),
          ],
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: child);
    }
    return child;
  }
}
