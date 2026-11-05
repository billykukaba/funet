import 'package:flutter/foundation.dart';

/// Structured startup and voice pipeline logs for FUNET/Omni (debug builds only).
abstract final class VoicePipelineLog {
  static void _log(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print(message);
    }
  }

  static void appStart() => _log('APP_START');

  static void runApp() => _log('RUN_APP');

  static void firstFrame() => _log('FIRST_FRAME');

  static void homeReady() => _log('HOME_READY');

  static void omniInit() => _log('OMNI_INIT');

  static void omniReady() => _log('OMNI_READY');

  static void voiceReady() => _log('VOICE_READY');

  static void micClicked() => _log('MIC_CLICKED');

  static void sttInit() => _log('STT_INIT');

  static void sttAvailable() => _log('STT_AVAILABLE');

  static void sttListeningStarted() => _log('STT_LISTENING_STARTED');

  static void sttResult(String text) => _log('STT_RESULT: $text');

  static void voiceText(String text) => _log('VOICE_TEXT: $text');

  static void emptyVoiceText() => _log('EMPTY_VOICE_TEXT');

  static void omniApiSent(String text) => _log('OMNI_API_SENT: $text');

  static void omniApiResponse(String action, String message) =>
      _log('OMNI_API_RESPONSE: action=$action message=$message');

  static void omniApiError(Object error) => _log('OMNI_API_ERROR: $error');

  static void funetActionExecuted(String action) =>
      _log('FUNET_ACTION_EXECUTED: $action');

  static void ttsStarted() => _log('TTS_STARTED');

  static void ttsFinished() => _log('TTS_FINISHED');

  static void omniMicInit() => _log('OMNI_MIC_INIT');

  static void omniMicReady() => _log('OMNI_MIC_READY');

  static void omniListeningStarted() => sttListeningStarted();

  static void omniListeningStoppedUnexpectedly() =>
      _log('OMNI_LISTENING_STOPPED_UNEXPECTEDLY');

  static void omniListeningRestarted() => _log('OMNI_LISTENING_RESTARTED');

  static void omniProcessingStart() => _log('OMNI_PROCESSING_START');

  static void omniListeningResumed() => _log('OMNI_LISTENING_RESUMED');

  static void omniError(Object error) => _log('OMNI_ERROR: $error');

  @Deprecated('Use micClicked')
  static void omniMicClicked() => micClicked();

  @Deprecated('Use voiceText')
  static void omniUserText(String text) => voiceText(text);

  @Deprecated('Use ttsStarted')
  static void omniTtsStart() => ttsStarted();

  @Deprecated('Use ttsFinished')
  static void omniTtsEnd() => ttsFinished();
}
