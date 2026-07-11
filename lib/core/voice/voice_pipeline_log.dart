/// Structured startup and voice pipeline logs for FUNET/Jarvis.
abstract final class VoicePipelineLog {
  static void appStart() {
    // ignore: avoid_print
    print('APP_START');
  }

  static void runApp() {
    // ignore: avoid_print
    print('RUN_APP');
  }

  static void firstFrame() {
    // ignore: avoid_print
    print('FIRST_FRAME');
  }

  static void homeReady() {
    // ignore: avoid_print
    print('HOME_READY');
  }

  static void jarvisInit() {
    // ignore: avoid_print
    print('JARVIS_INIT');
  }

  static void jarvisReady() {
    // ignore: avoid_print
    print('JARVIS_READY');
  }

  static void voiceReady() {
    // ignore: avoid_print
    print('VOICE_READY');
  }

  static void micClicked() {
    // ignore: avoid_print
    print('MIC_CLICKED');
  }

  static void sttInit() {
    // ignore: avoid_print
    print('STT_INIT');
  }

  static void sttAvailable() {
    // ignore: avoid_print
    print('STT_AVAILABLE');
  }

  static void sttListeningStarted() {
    // ignore: avoid_print
    print('STT_LISTENING_STARTED');
  }

  static void sttResult(String text) {
    // ignore: avoid_print
    print('STT_RESULT: $text');
  }

  static void voiceText(String text) {
    // ignore: avoid_print
    print('VOICE_TEXT: $text');
  }

  static void emptyVoiceText() {
    // ignore: avoid_print
    print('EMPTY_VOICE_TEXT');
  }

  static void jarvisApiSent(String text) {
    // ignore: avoid_print
    print('JARVIS_API_SENT: $text');
  }

  static void jarvisApiResponse(String action, String message) {
    // ignore: avoid_print
    print('JARVIS_API_RESPONSE: action=$action message=$message');
  }

  static void jarvisApiError(Object error) {
    // ignore: avoid_print
    print('JARVIS_API_ERROR: $error');
  }

  static void funetActionExecuted(String action) {
    // ignore: avoid_print
    print('FUNET_ACTION_EXECUTED: $action');
  }

  static void ttsStarted() {
    // ignore: avoid_print
    print('TTS_STARTED');
  }

  static void ttsFinished() {
    // ignore: avoid_print
    print('TTS_FINISHED');
  }

  static void jarvisMicInit() {
    // ignore: avoid_print
    print('JARVIS_MIC_INIT');
  }

  static void jarvisMicReady() {
    // ignore: avoid_print
    print('JARVIS_MIC_READY');
  }

  static void jarvisListeningStarted() => sttListeningStarted();

  static void jarvisListeningStoppedUnexpectedly() {
    // ignore: avoid_print
    print('JARVIS_LISTENING_STOPPED_UNEXPECTEDLY');
  }

  static void jarvisListeningRestarted() {
    // ignore: avoid_print
    print('JARVIS_LISTENING_RESTARTED');
  }

  static void jarvisProcessingStart() {
    // ignore: avoid_print
    print('JARVIS_PROCESSING_START');
  }

  static void jarvisListeningResumed() {
    // ignore: avoid_print
    print('JARVIS_LISTENING_RESUMED');
  }

  static void jarvisError(Object error) {
    // ignore: avoid_print
    print('JARVIS_ERROR: $error');
  }

  @Deprecated('Use micClicked')
  static void jarvisMicClicked() => micClicked();

  @Deprecated('Use voiceText')
  static void jarvisUserText(String text) => voiceText(text);

  @Deprecated('Use ttsStarted')
  static void jarvisTtsStart() => ttsStarted();

  @Deprecated('Use ttsFinished')
  static void jarvisTtsEnd() => ttsFinished();
}
