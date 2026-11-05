import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/widgets/funet_loader.dart';

/// Microphone indicator — shows Omni permanent listen state.
class OmniMicButton extends StatelessWidget {
  const OmniMicButton({super.key});

  @override
  Widget build(BuildContext context) {
    final voiceState = BackgroundVoiceService.instance.voiceState;

    return ListenableBuilder(
      listenable: voiceState,
      builder: (context, _) {
        final micReady = voiceState.isOmniMicReady;
        final paused = voiceState.userPausedListening;
        final processing = voiceState.isOmniProcessing;
        final speaking = voiceState.isOmniSpeaking;
        final active = micReady && !paused;

        return FloatingActionButton.small(
          heroTag: 'omni_mic',
          tooltip: paused
              ? 'Reprendre Omni'
              : speaking
                  ? 'Omni parle'
                  : 'Omni écoute',
          backgroundColor: active
              ? (speaking
                  ? FunetColors.gold.withOpacity(0.85)
                  : Theme.of(context).colorScheme.error.withOpacity(0.85))
              : null,
          onPressed: () =>
              BackgroundVoiceService.instance.startVoiceCommand(context),
          child: processing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: FunetLoader.compact(),
                )
              : FunetIcon(
                  active ? FunetSymbols.mic : FunetSymbols.micNone,
                  filled: active,
                  color: active ? Colors.white : null,
                ),
        );
      },
    );
  }
}
