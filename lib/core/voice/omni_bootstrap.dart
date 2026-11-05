import 'dart:async';

import 'package:funet/core/omni/omni_alert_service.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Deferred Omni bootstrap — never blocks [runApp] or first frame.
abstract final class OmniBootstrap {
  static const _initTimeout = Duration(seconds: 8);
  static const _retryDelay = Duration(seconds: 5);
  static const _maxAttempts = 3;

  static var _initInFlight = false;
  static var _omniReady = false;

  /// Called via [Future.microtask] after [FIRST_FRAME].
  static void initBackground() {
    if (_omniReady || _initInFlight) return;
    _initInFlight = true;
    unawaited(_initWithRetry());
  }

  static Future<void> _initWithRetry() async {
    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      VoicePipelineLog.omniInit();
      try {
        final ready = await BackgroundVoiceService.instance
            .initOmni()
            .timeout(_initTimeout, onTimeout: () {
          throw TimeoutException('Omni background init timeout');
        });
        if (!ready) {
          throw StateError('Omni voice services not ready');
        }
        _omniReady = true;
        VoicePipelineLog.omniReady();
        _initInFlight = false;
        _scheduleAlerts();
        return;
      } catch (error) {
        VoicePipelineLog.omniError(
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
        OmniAlertService.instance.start();
      } catch (error) {
        VoicePipelineLog.omniError('OmniAlertService: $error');
      }
    });
  }

  @Deprecated('Use initBackground')
  static void initAfterUi() => initBackground();
}
