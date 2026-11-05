import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_for_you_nav_icon.dart';
import 'package:funet/core/widgets/funet_live_nav_icon.dart';
import 'package:funet/core/widgets/funet_navigation_item_visual.dart';

enum FlowSubFeature { pourToi, live }

/// Flow top bar — Pour toi · Live / En direct (toujours visibles).
class FlowSubFeatureBar extends StatelessWidget {
  const FlowSubFeatureBar({
    super.key,
    required this.active,
    required this.onChanged,
  });

  final FlowSubFeature active;
  final ValueChanged<FlowSubFeature> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          _PourToiSubFeatureItem(
            selected: active == FlowSubFeature.pourToi,
            onTap: () => onChanged(FlowSubFeature.pourToi),
          ),
          const SizedBox(width: 18),
          _LiveSubFeatureItem(
            selected: active == FlowSubFeature.live,
            onTap: () => onChanged(FlowSubFeature.live),
          ),
        ],
      ),
    );
  }
}

class _PourToiSubFeatureItem extends StatefulWidget {
  const _PourToiSubFeatureItem({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PourToiSubFeatureItem> createState() => _PourToiSubFeatureItemState();
}

class _PourToiSubFeatureItemState extends State<_PourToiSubFeatureItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FunetNavigationItemVisual(
              active: widget.selected,
              label: 'Pour toi',
              icon: FunetForYouNavIcon(
                active: widget.selected,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: widget.selected ? 48 : 0,
              decoration: BoxDecoration(
                color: FunetColorRoles.activeIndicator,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.selected
                    ? [
                        BoxShadow(
                          color: FunetColorRoles.activeIndicator
                              .withValues(alpha: 0.55),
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

class _LiveSubFeatureItem extends StatefulWidget {
  const _LiveSubFeatureItem({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  State<_LiveSubFeatureItem> createState() => _LiveSubFeatureItemState();
}

class _LiveSubFeatureItemState extends State<_LiveSubFeatureItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIndicator;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FunetLiveNavIcon(
                  active: widget.selected,
                  size: 27,
                ),
                const SizedBox(width: 8),
                Text(
                  'Lives',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(en direct)',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    color: color.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: widget.selected ? 72 : 0,
              decoration: BoxDecoration(
                color: FunetColorRoles.activeIndicator,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.selected
                    ? [
                        BoxShadow(
                          color: FunetColorRoles.activeIndicator
                              .withValues(alpha: 0.55),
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
