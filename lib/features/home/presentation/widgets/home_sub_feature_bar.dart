import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_tendance_icon.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/classement_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/tendance_fullscreen.dart';

enum HomeSubFeature { explore, tendance, classement, alertes }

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
              color: active == HomeSubFeature.tendance
                  ? FunetColors.cyan
                  : Colors.white.withOpacity(0.85),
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
    final color =
        widget.selected ? FunetColors.cyan : Colors.white.withOpacity(0.85);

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
                      color: color,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: widget.selected ? 36 : 0,
              decoration: BoxDecoration(
                color: FunetColors.cyan,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.selected
                    ? [
                        BoxShadow(
                          color: FunetColors.cyan.withOpacity(0.55),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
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
