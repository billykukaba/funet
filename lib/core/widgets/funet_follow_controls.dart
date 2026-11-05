import 'package:flutter/material.dart';
import 'package:funet/core/interactions/follow_notification_preference.dart';
import 'package:funet/core/social/funet_social_relation_kind.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_haptics.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_notification_bell_button.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';

/// Contrôles de relation sociale : Suivre / Suivi (+ cloche).
///
/// Défaut [FunetSocialRelationKind.personalFollow].
/// [channelSubscribe] = profil Chaîne FUNET uniquement.
class FunetFollowControls extends StatefulWidget {
  const FunetFollowControls({
    super.key,
    required this.following,
    required this.onFollowChanged,
    this.relationKind = FunetSocialRelationKind.personalFollow,
    this.notificationPreference,
    this.onNotificationPreferenceChanged,
    this.compact = false,
    this.expanded = false,
    this.confirmUnfollow = true,
    this.messageButton,
  });

  final bool following;

  /// Type de relation affiché (libellés + dialogue de confirmation).
  final FunetSocialRelationKind relationKind;

  /// Appelé avec `true` à l’activation, `false` à la désactivation confirmée.
  final ValueChanged<bool> onFollowChanged;

  final FollowNotificationPreference? notificationPreference;
  final ValueChanged<FollowNotificationPreference>?
      onNotificationPreferenceChanged;

  final bool compact;
  final bool expanded;
  final bool confirmUnfollow;

  /// Bouton Message optionnel (profil) — placé après la cloche.
  final Widget? messageButton;

  @override
  State<FunetFollowControls> createState() => _FunetFollowControlsState();
}

class _FunetFollowControlsState extends State<FunetFollowControls> {
  late FollowNotificationPreference _preference;
  var _playBellAnimation = false;

  @override
  void initState() {
    super.initState();
    _preference =
        widget.notificationPreference ?? FollowNotificationPreference.all;
  }

  @override
  void didUpdateWidget(covariant FunetFollowControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.notificationPreference != null &&
        widget.notificationPreference != oldWidget.notificationPreference) {
      _preference = widget.notificationPreference!;
    }
    if (widget.following && !oldWidget.following) {
      setState(() => _playBellAnimation = true);
      _lightHaptic();
    }
    if (!widget.following && oldWidget.following) {
      setState(() {
        _playBellAnimation = false;
        _preference = FollowNotificationPreference.all;
      });
    }
  }

  void _lightHaptic() {
    FunetHaptics.light();
  }

  void _setPreference(FollowNotificationPreference value) {
    setState(() => _preference = value);
    widget.onNotificationPreferenceChanged?.call(value);
  }

  Future<void> _onFollowTap() async {
    if (!widget.following) {
      widget.onFollowChanged(true);
      return;
    }
    if (!widget.confirmUnfollow) {
      widget.onFollowChanged(false);
      return;
    }
    final kind = widget.relationKind;
    final confirmed = await showFunetDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FunetColorRoles.surfaceElevated,
        title: Text(FunetFollowLabels.confirmUnfollowTitle(kind)),
        content: Text(FunetFollowLabels.confirmUnfollowBody(kind)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              FunetFollowLabels.confirmUnfollowAction(kind),
              style: const TextStyle(color: FunetColorRoles.destructiveAction),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onFollowChanged(false);
    }
  }

  Future<void> _openNotificationMenu() async {
    final next = await showFunetBottomSheet<FollowNotificationPreference>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: _FollowNotificationMenu(selected: _preference),
      ),
    );
    if (next != null && mounted) {
      _setPreference(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gap = widget.compact ? 8.0 : 10.0;

    final followBtn = FunetFollowButton(
      following: widget.following,
      relationKind: widget.relationKind,
      onPressed: _onFollowTap,
      compact: widget.compact,
      expanded: false,
    );

    final bell = widget.following
        ? FunetNotificationBellButton(
            preference: _preference,
            compact: widget.compact,
            playAppearAnimation: _playBellAnimation,
            onAppearAnimationCompleted: () {
              if (mounted) setState(() => _playBellAnimation = false);
            },
            onPressed: _openNotificationMenu,
          )
        : null;

    if (widget.expanded) {
      if (!widget.following) {
        return FunetFollowButton(
          following: false,
          relationKind: widget.relationKind,
          onPressed: _onFollowTap,
          expanded: true,
          compact: widget.compact,
        );
      }
      return Row(
        children: [
          Flexible(child: followBtn),
          SizedBox(width: gap),
          if (bell != null) bell,
          if (widget.messageButton != null) ...[
            SizedBox(width: gap),
            Expanded(child: widget.messageButton!),
          ],
        ],
      );
    }

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        followBtn,
        if (bell != null) bell,
        if (widget.messageButton != null) widget.messageButton!,
      ],
    );
  }
}

class _FollowNotificationMenu extends StatelessWidget {
  const _FollowNotificationMenu({required this.selected});

  final FollowNotificationPreference selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: FunetColorRoles.neutralBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final pref in FollowNotificationPreference.values)
              _PreferenceTile(
                preference: pref,
                selected: pref == selected,
                onTap: () => Navigator.of(context).pop(pref),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceTile extends StatelessWidget {
  const _PreferenceTile({
    required this.preference,
    required this.selected,
    required this.onTap,
  });

  final FollowNotificationPreference preference;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (preference) {
        FollowNotificationPreference.all => FunetSymbols.notificationsActive,
        FollowNotificationPreference.personalized => FunetSymbols.notifications,
        FollowNotificationPreference.none => FunetSymbols.notificationsOff,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: preference.semanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: FunetRadius.buttonBorder,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Row(
              children: [
                FunetIcon(
                  _icon,
                  size: 22,
                  color: selected
                      ? FunetColorRoles.activeIndicator
                      : FunetColorRoles.neutralIcon,
                  filled: preference == FollowNotificationPreference.all,
                ),
                const SizedBox(width: FunetSpacing.m),
                Expanded(
                  child: Text(
                    preference.label,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? FunetColorRoles.textPrimary
                          : FunetColorRoles.secondaryText,
                    ),
                  ),
                ),
                if (selected)
                  const FunetIcon(
                    FunetSymbols.check,
                    size: 20,
                    color: FunetColorRoles.activeIndicator,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
