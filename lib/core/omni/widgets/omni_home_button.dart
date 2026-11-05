import 'package:flutter/material.dart';
import 'package:funet/core/omni/widgets/omni_face_avatar.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/features/omni/presentation/omni_voice_space_page.dart';

/// Home Omni entry — opens the vocal conversation space.
class OmniHomeButton extends StatelessWidget {
  const OmniHomeButton({super.key, this.active = false});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => OmniVoiceSpacePage.open(context),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? FunetColorRoles.omniListening
                  : FunetColorRoles.fusionIdleBorder,
            ),
          ),
          child: OmniFaceAvatar(size: 52, active: active),
        ),
      ),
    );
  }
}
