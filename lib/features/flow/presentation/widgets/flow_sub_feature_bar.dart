import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/flow/presentation/widgets/flow_live_icon.dart';

/// Flow top bar — single LIVE sub-feature (not the main page).
class FlowSubFeatureBar extends StatelessWidget {
  const FlowSubFeatureBar({
    super.key,
    required this.liveActive,
    required this.onLiveTap,
  });

  final bool liveActive;
  final VoidCallback onLiveTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: _LiveSubFeatureButton(
          selected: liveActive,
          onTap: onLiveTap,
        ),
      ),
    );
  }
}

class _LiveSubFeatureButton extends StatefulWidget {
  const _LiveSubFeatureButton({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  State<_LiveSubFeatureButton> createState() => _LiveSubFeatureButtonState();
}

class _LiveSubFeatureButtonState extends State<_LiveSubFeatureButton> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.selected
                ? FunetColors.cyan.withOpacity(0.14)
                : Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FlowLiveIcon(selected: widget.selected, size: 20),
              const SizedBox(width: 8),
              Text(
                'Live',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: widget.selected
                      ? FunetColors.cyan
                      : Colors.white.withOpacity(0.88),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
