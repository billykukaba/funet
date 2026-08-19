import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/widgets/jarvis_face_avatar.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/voice/background_voice_service.dart';

/// Full-screen Jarvis vocal conversation space.
class JarvisVoiceSpacePage extends StatefulWidget {
  const JarvisVoiceSpacePage({super.key});

  static Future<void> open(BuildContext context) {
    return pushFunetPage(
      context,
      const JarvisVoiceSpacePage(),
      fullscreenDialog: true,
    );
  }

  @override
  State<JarvisVoiceSpacePage> createState() => _JarvisVoiceSpacePageState();
}

class _JarvisVoiceSpacePageState extends State<JarvisVoiceSpacePage> {
  @override
  void initState() {
    super.initState();
    ContextEngine.instance.updateContext(currentScreen: 'jarvis');
    BackgroundVoiceService.instance.voiceState.setCurrentScreen('jarvis');
  }

  @override
  void dispose() {
    final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 0;
    final screen = ContextEngine.screenForTab(tab);
    ContextEngine.instance.updateContext(
      currentScreen: screen,
      currentTabIndex: tab,
    );
    BackgroundVoiceService.instance.voiceState.setCurrentScreen(screen);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = BackgroundVoiceService.instance.voiceState;

    return Scaffold(
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Jarvis'),
        leading: IconButton(
          icon: const FunetIcon(FunetSymbols.close),
          onPressed: () {
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        actions: [
          ListenableBuilder(
            listenable: voiceState,
            builder: (context, _) {
              return IconButton(
                tooltip: voiceState.userPausedListening
                    ? 'Reprendre l\'écoute'
                    : 'Mettre en pause',
                onPressed: () => BackgroundVoiceService.instance
                    .toggleListening(context),
                icon: FunetIcon(
                  voiceState.isJarvisMicActive || voiceState.isJarvisListening
                      ? FunetSymbols.mic
                      : FunetSymbols.micOff,
                  color: voiceState.isJarvisMicActive ||
                          voiceState.isJarvisListening
                      ? FunetColors.gold
                      : Colors.white54,
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: voiceState,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  JarvisFaceAvatar(
                    size: 120,
                    active: voiceState.isJarvisMicActive ||
                        voiceState.isJarvisProcessing ||
                        voiceState.isJarvisSpeaking,
                    showLabels: true,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    voiceState.isJarvisSpeaking
                        ? 'Jarvis répond…'
                        : voiceState.isJarvisProcessing
                            ? 'Jarvis réfléchit…'
                            : voiceState.isJarvisMicActive
                                ? 'Je t\'écoute'
                                : voiceState.userPausedListening
                                    ? 'Micro en pause'
                                    : 'Initialisation du micro…',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: FunetColors.goldSoft,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Parle naturellement. Jarvis n\'agit que sur demande claire.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white60,
                        ),
                  ),
                  const SizedBox(height: 24),
                  if (voiceState.lastRecognizedText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        voiceState.lastRecognizedText,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  const Spacer(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
