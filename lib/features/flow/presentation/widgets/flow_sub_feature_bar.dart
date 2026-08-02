import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/flow/presentation/widgets/flow_live_icon.dart';

enum FlowSubFeature { pourToi, live }

/// Flow top bar — Pour toi · Live (toujours visibles, soulignement bleu).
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
          _SubFeatureItem(
            label: 'Pour toi',
            icon: FunetSymbols.playCircle,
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

class _SubFeatureItem extends StatefulWidget {
  const _SubFeatureItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SubFeatureItem> createState() => _SubFeatureItemState();
}

class _SubFeatureItemState extends State<_SubFeatureItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color =
        widget.selected ? FunetColorRoles.activeIndicator : FunetColorRoles.inactiveIndicator;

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
                FunetIcon(widget.icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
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
                          color: FunetColorRoles.activeIndicator.withOpacity(0.55),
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
    final color =
        widget.selected ? FunetColorRoles.activeIndicator : FunetColorRoles.inactiveIndicator;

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
                FlowLiveIcon(selected: widget.selected, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Live',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 3,
              width: widget.selected ? 36 : 0,
              decoration: BoxDecoration(
                color: FunetColorRoles.activeIndicator,
                borderRadius: BorderRadius.circular(2),
                boxShadow: widget.selected
                    ? [
                        BoxShadow(
                          color: FunetColorRoles.activeIndicator.withOpacity(0.55),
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
