import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/classement_fullscreen.dart';
import 'package:funet/features/home/presentation/fullscreen/explore_fullscreen.dart';

/// Home sub-features — icons only; content opens on tap.
class HomeSubFeatureBar extends StatelessWidget {
  const HomeSubFeatureBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _SubFeatureButton(
            label: 'Classement',
            icon: Icons.groups_rounded,
            onTap: () => ClassementFullscreen.open(context),
          ),
          _SubFeatureButton(
            label: 'Explore',
            icon: Icons.public,
            onTap: () => ExploreFullscreen.open(context),
          ),
          _SubFeatureButton(
            label: 'Alertes',
            icon: Icons.notifications_outlined,
            onTap: () => AlertesFullscreen.open(context),
          ),
        ],
      ),
    );
  }
}

class _SubFeatureButton extends StatefulWidget {
  const _SubFeatureButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_SubFeatureButton> createState() => _SubFeatureButtonState();
}

class _SubFeatureButtonState extends State<_SubFeatureButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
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
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
              child: Icon(
                widget.icon,
                size: 28,
                color: FunetColors.cyan,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
