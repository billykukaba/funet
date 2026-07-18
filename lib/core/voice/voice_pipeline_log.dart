import 'package:flutter/foundation.dart';

/// Structured startup and voice pipeline logs for FUNET/Jarvis (debug builds only).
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

  static void jarvisInit() => _log('JARVIS_INIT');

  static void jarvisReady() => _log('JARVIS_READY');

  static void voiceReady() => _log('VOICE_READY');

  static void micClicked() => _log('MIC_CLICKED');

  static void sttInit() => _log('STT_INIT');

  static void sttAvailable() => _log('STT_AVAILABLE');

  static void sttListeningStarted() => _log('STT_LISTENING_STARTED');

  static void sttResult(String text) => _log('STT_RESULT: $text');

  static void voiceText(String text) => _log('VOICE_TEXT: $text');

  static void emptyVoiceText() => _log('EMPTY_VOICE_TEXT');

  static void jarvisApiSent(String text) => _log('JARVIS_API_SENT: $text');

  static void jarvisApiResponse(String action, String message) =>
      _log('JARVIS_API_RESPONSE: action=$action message=$message');

  static void jarvisApiError(Object error) => _log('JARVIS_API_ERROR: $error');

  static void funetActionExecuted(String action) =>
      _log('FUNET_ACTION_EXECUTED: $action');

  static void ttsStarted() => _log('TTS_STARTED');

  static void ttsFinished() => _log('TTS_FINISHED');

  static void jarvisMicInit() => _log('JARVIS_MIC_INIT');

  static void jarvisMicReady() => _log('JARVIS_MIC_READY');

  static void jarvisListeningStarted() => sttListeningStarted();

  static void jarvisListeningStoppedUnexpectedly() =>
      _log('JARVIS_LISTENING_STOPPED_UNEXPECTEDLY');

  static void jarvisListeningRestarted() => _log('JARVIS_LISTENING_RESTARTED');

  static void jarvisProcessingStart() => _log('JARVIS_PROCESSING_START');

  static void jarvisListeningResumed() => _log('JARVIS_LISTENING_RESUMED');

  static void jarvisError(Object error) => _log('JARVIS_ERROR: $error');

  @Deprecated('Use micClicked')
  static void jarvisMicClicked() => micClicked();

  @Deprecated('Use voiceText')
  static void jarvisUserText(String text) => voiceText(text);

  @Deprecated('Use ttsStarted')
  static void jarvisTtsStart() => ttsStarted();

  @Deprecated('Use ttsFinished')
  static void jarvisTtsEnd() => ttsFinished();
}
