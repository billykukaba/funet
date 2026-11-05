import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/voice/omni_bootstrap.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_ingress.dart';

/// Logs first frame and schedules deferred Omni background init.
class FunetStartupBinder extends StatefulWidget {
  const FunetStartupBinder({super.key, required this.child});

  final Widget child;

  /// Désactive l’init Omni (évite les timers pendants dans `flutter test`).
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
          OmniBootstrap.initBackground();
        } catch (error) {
          VoicePipelineLog.omniError('OmniBootstrap: $error');
        }
        unawaited(FunetPhoneAlertIngress.prepare());
      });
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
