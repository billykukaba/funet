import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_tendance_icon.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/classement_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/tendance_fullscreen.dart';

enum HomeSubFeature { explore, tendance, classement, alertes }

/// Couleur unique des icônes inactives — entièrement blanches.
const Color _kInactiveIconWhite = Colors.white;

/// Home sub-features — Explore · Tendance · Classement · Alertes (toujours visibles).
class HomeSubFeatureBar extends StatelessWidget {
  const HomeSubFeatureBar({
    super.key,
    required this.active,
    required this.onChanged,
  });

  final HomeSubFeature active;
  final ValueChanged<HomeSubFeature> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _SubFeatureButton(
            label: 'Explore',
            icon: FunetSymbols.publicGlobe,
            selected: active == HomeSubFeature.explore,
            onTap: () => onChanged(HomeSubFeature.explore),
          ),
          _SubFeatureButton(
            label: 'Tendance',
            iconWidget: FunetTendanceIcon(
              size: FunetIconSizes.subFeature,
              filled: active == HomeSubFeature.tendance,
              color: active == HomeSubFeature.tendance
                  ? FunetColorRoles.activeIndicator
                  : _kInactiveIconWhite,
            ),
            selected: active == HomeSubFeature.tendance,
            onTap: () => onChanged(HomeSubFeature.tendance),
          ),
          _SubFeatureButton(
            label: 'Classement',
            icon: FunetSymbols.leaderboard,
            selected: active == HomeSubFeature.classement,
            onTap: () => onChanged(HomeSubFeature.classement),
          ),
          _SubFeatureButton(
            label: 'Alertes',
            icon: FunetSymbols.notifications,
            selected: active == HomeSubFeature.alertes,
            onTap: () => onChanged(HomeSubFeature.alertes),
          ),
        ],
      ),
    );
  }
}

class _SubFeatureButton extends StatefulWidget {
  const _SubFeatureButton({
    required this.label,
    required this.onTap,
    required this.selected,
    this.icon,
    this.iconWidget,
  });

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SubFeatureButton> createState() => _SubFeatureButtonState();
}

class _SubFeatureButtonState extends State<_SubFeatureButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    // Actif = accent existant ; inactif = icône entièrement blanche.
    final iconColor = widget.selected
        ? FunetColorRoles.activeIndicator
        : _kInactiveIconWhite;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: Center(
                child: widget.iconWidget ??
                    FunetIcon(
                      widget.icon!,
                      size: FunetIconSizes.subFeature,
                      color: iconColor,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: widget.selected
                    ? FunetColorRoles.activeIndicator
                    : FunetColorRoles.inactiveIndicator,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: widget.selected ? 36 : 0,
              decoration: BoxDecoration(
                color: FunetColorRoles.activeIndicator,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panels embarqués (barre Home toujours visible).
class HomeTendancePanel extends StatelessWidget {
  const HomeTendancePanel({super.key});

  @override
  Widget build(BuildContext context) => const TendanceEmbeddedView();
}

class HomeClassementPanel extends StatelessWidget {
  const HomeClassementPanel({super.key});

  @override
  Widget build(BuildContext context) => const ClassementEmbeddedView();
}

class HomeAlertesPanel extends StatelessWidget {
  const HomeAlertesPanel({super.key});

  @override
  Widget build(BuildContext context) => const AlertesEmbeddedView();
}
