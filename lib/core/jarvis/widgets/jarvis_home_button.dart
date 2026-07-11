import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/widgets/jarvis_face_avatar.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/features/jarvis/presentation/jarvis_voice_space_page.dart';

/// Home Jarvis entry — opens the vocal conversation space.
class JarvisHomeButton extends StatelessWidget {
  const JarvisHomeButton({super.key, this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => JarvisVoiceSpacePage.open(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? FunetColors.gold
                  : FunetColors.gold.withOpacity(0.35),
            ),
          ),
          child: JarvisFaceAvatar(size: 52, active: active),
        ),
      ),
    );
  }
}
