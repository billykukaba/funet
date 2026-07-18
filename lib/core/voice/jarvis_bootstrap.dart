import 'dart:async';

import 'package:funet/core/jarvis/jarvis_alert_service.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Deferred Jarvis bootstrap — never blocks [runApp] or first frame.
abstract final class JarvisBootstrap {
  static const _initTimeout = Duration(seconds: 8);
  static const _retryDelay = Duration(seconds: 5);
  static const _maxAttempts = 3;

  static var _initInFlight = false;
  static var _jarvisReady = false;

  /// Called via [Future.microtask] after [FIRST_FRAME].
  static void initBackground() {
    if (_jarvisReady || _initInFlight) return;
    _initInFlight = true;
    unawaited(_initWithRetry());
  }

  static Future<void> _initWithRetry() async {
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      VoicePipelineLog.jarvisInit();
      try {
        final ready = await BackgroundVoiceService.instance
            .initJarvis()
            .timeout(_initTimeout, onTimeout: () {
          throw TimeoutException('Jarvis background init timeout');
        });
        if (!ready) {
          throw StateError('Jarvis voice services not ready');
        }
        _jarvisReady = true;
        VoicePipelineLog.jarvisReady();
        _initInFlight = false;
        _scheduleAlerts();
        return;
      } catch (error) {
        VoicePipelineLog.jarvisError(
          'attempt $attempt/$_maxAttempts: $error',
        );
        if (attempt < _maxAttempts) {
          await Future<void>.delayed(_retryDelay);
        }
      }
    }
    _initInFlight = false;
  }

  static void _scheduleAlerts() {
    Future<void>.delayed(const Duration(seconds: 15), () {
      try {
        JarvisAlertService.instance.start();
      } catch (error) {
        VoicePipelineLog.jarvisError('JarvisAlertService: $error');
      }
    });
  }

  @Deprecated('Use initBackground')
  static void initAfterUi() => initBackground();
}
