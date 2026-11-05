import 'package:flutter/material.dart';
import 'package:funet/core/interactions/follow_notification_preference.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_haptics.dart';
import 'package:funet/core/widgets/funet_notification_bell_button.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/home/presentation/abonner/abonner_magnetic_subscribe.dart';

/// Contrôles follow S’abonner — même logique que [FunetFollowControls],
/// bouton visuel = [AbonnerMagneticSubscribe].
class AbonnerFollowControls extends StatefulWidget {
  const AbonnerFollowControls({
    super.key,
    required this.following,
    required this.onFollowChanged,
    this.confirmUnfollow = true,
  });

  final bool following;
  final ValueChanged<bool> onFollowChanged;
  final bool confirmUnfollow;

  @override
  State<AbonnerFollowControls> createState() => _AbonnerFollowControlsState();
}

class _AbonnerFollowControlsState extends State<AbonnerFollowControls> {
  var _preference = FollowNotificationPreference.all;
  var _playBellAnimation = false;

  @override
  void didUpdateWidget(covariant AbonnerFollowControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.following && !oldWidget.following) {
      setState(() => _playBellAnimation = true);
      FunetHaptics.light();
    }
    if (!widget.following && oldWidget.following) {
      setState(() {
        _playBellAnimation = false;
        _preference = FollowNotificationPreference.all;
      });
    }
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
    final confirmed = await showFunetDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FunetColorRoles.surfaceElevated,
        title: const Text('Se désabonner ?'),
        content: const Text(
          'Tu ne recevras plus les publications de cet utilisateur dans ton fil d’abonnements.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Se désabonner',
              style: TextStyle(color: FunetColorRoles.destructiveAction),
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
      setState(() => _preference = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AbonnerMagneticSubscribe(
          following: widget.following,
          onPressed: _onFollowTap,
        ),
        if (widget.following) ...[
          const SizedBox(width: 8),
          FunetNotificationBellButton(
            preference: _preference,
            compact: true,
            playAppearAnimation: _playBellAnimation,
            onAppearAnimationCompleted: () {
              if (mounted) setState(() => _playBellAnimation = false);
            },
            onPressed: _openNotificationMenu,
          ),
        ],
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
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            for (final pref in FollowNotificationPreference.values)
              ListTile(
                title: Text(pref.label),
                trailing: pref == selected
                    ? Icon(
                        Icons.check_rounded,
                        color: FunetColorRoles.activeIndicator,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(pref),
              ),
          ],
        ),
      ),
    );
  }
}
