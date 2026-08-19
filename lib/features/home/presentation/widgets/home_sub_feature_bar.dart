import 'package:flutter/material.dart';
import 'package:funet/core/notifications/funet_activity_badge_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_ranking_nav_icon.dart';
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
    return ListenableBuilder(
      listenable: FunetActivityBadgeStore.instance,
      builder: (context, _) {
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
                iconWidget: FunetRankingNavIcon(
                  size: FunetIconSizes.subFeature,
                  selected: active == HomeSubFeature.classement,
                  color: active == HomeSubFeature.classement
                      ? FunetColorRoles.activeIndicator
                      : _kInactiveIconWhite,
                ),
                selected: active == HomeSubFeature.classement,
                onTap: () => onChanged(HomeSubFeature.classement),
              ),
              _SubFeatureButton(
                label: 'Alertes',
                icon: FunetSymbols.notifications,
                selected: active == HomeSubFeature.alertes,
                onTap: () => onChanged(HomeSubFeature.alertes),
                showBadge: FunetActivityBadgeStore.instance
                    .has(FunetActivityBadge.alerts),
              ),
            ],
          ),
        );
      },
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
    this.showBadge = false,
  });

  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final bool selected;
  final VoidCallback onTap;
  final bool showBadge;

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
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  widget.iconWidget ??
                      FunetIcon(
                        widget.icon!,
                        size: FunetIconSizes.subFeature,
                        color: iconColor,
                      ),
                  if (widget.showBadge)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE53935),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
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
  Widget build(BuildContext context) =>
      const TendanceEmbeddedView(
        hideTitleHeader: true,
        publicationsFirst: true,
      );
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
