import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/widgets/funet_loader.dart';

/// Microphone indicator — shows Jarvis permanent listen state.
class JarvisMicButton extends StatelessWidget {
  const JarvisMicButton({super.key});

  @override
  Widget build(BuildContext context) {
    final voiceState = BackgroundVoiceService.instance.voiceState;

    return ListenableBuilder(
      listenable: voiceState,
      builder: (context, _) {
        final micReady = voiceState.isJarvisMicReady;
        final paused = voiceState.userPausedListening;
        final processing = voiceState.isJarvisProcessing;
        final speaking = voiceState.isJarvisSpeaking;
        final active = micReady && !paused;

        return FloatingActionButton.small(
          heroTag: 'jarvis_mic',
          tooltip: paused
              ? 'Reprendre Jarvis'
              : speaking
                  ? 'Jarvis parle'
                  : 'Jarvis écoute',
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
