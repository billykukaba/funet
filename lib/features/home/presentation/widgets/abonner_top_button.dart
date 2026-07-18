import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/fullscreen/abonner_fullscreen.dart';

/// Home top bar — S'abonner (add friends / follow users).
class AbonnerTopButton extends StatefulWidget {
  const AbonnerTopButton({super.key});

  @override
  State<AbonnerTopButton> createState() => _AbonnerTopButtonState();
}

class _AbonnerTopButtonState extends State<AbonnerTopButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () => AbonnerFullscreen.open(context),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetIcon(
                FunetSymbols.person,
                color: FunetColors.cyan.withOpacity(0.95),
                size: 26,
              ),
              const SizedBox(height: 2),
              Text(
                "S'abonner",
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
