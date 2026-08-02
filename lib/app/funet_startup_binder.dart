import 'package:flutter/material.dart';
import 'package:funet/core/voice/jarvis_bootstrap.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Logs first frame and schedules deferred Jarvis background init.
class FunetStartupBinder extends StatefulWidget {
  const FunetStartupBinder({super.key, required this.child});

  final Widget child;

  /// Désactive l’init Jarvis (évite les timers pendants dans `flutter test`).
  static bool disableBackgroundInit = false;

  @override
  State<FunetStartupBinder> createState() => _FunetStartupBinderState();
}

class _FunetStartupBinderState extends State<FunetStartupBinder> {
  static var _firstFrameLogged = false;

  @override
  void initState() {
    super.initState();
    // Permettre plusieurs pumps de test dans la même VM.
    if (FunetStartupBinder.disableBackgroundInit) {
      _firstFrameLogged = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_firstFrameLogged) return;
      _firstFrameLogged = true;
      VoicePipelineLog.firstFrame();
      if (FunetStartupBinder.disableBackgroundInit) return;
      Future.microtask(() {
        try {
          JarvisBootstrap.initBackground();
        } catch (error) {
          VoicePipelineLog.jarvisError('JarvisBootstrap: $error');
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
