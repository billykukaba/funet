/// Performance markers for the FUNET voice pipeline.
class VoicePipelineTimings {
  VoicePipelineTimings() : _started = DateTime.now();

  final DateTime _started;
  int? micClickMs;
  int? sttResultMs;
  int? apiResponseMs;
  int? actionExecutedMs;
  int? ttsStartMs;

  int get _elapsedMs =>
      DateTime.now().difference(_started).inMilliseconds;

  void markMicClick() {
    micClickMs = _elapsedMs;
    // ignore: avoid_print
    print('MIC_CLICK_TIME: $micClickMs');
  }

  void markSttResult() {
    sttResultMs = _elapsedMs;
    // ignore: avoid_print
    print('STT_RESULT_TIME: $sttResultMs');
  }

  void markApiResponse() {
    apiResponseMs = _elapsedMs;
    // ignore: avoid_print
    print('API_RESPONSE_TIME: $apiResponseMs');
  }

  void markActionExecuted() {
    actionExecutedMs = _elapsedMs;
    // ignore: avoid_print
    print('ACTION_EXECUTED_TIME: $actionExecutedMs');
  }

  void markTtsStart() {
    ttsStartMs = _elapsedMs;
    // ignore: avoid_print
    print('TTS_START_TIME: $ttsStartMs');
  }

  void printTotal() {
    // ignore: avoid_print
    print('TOTAL_VOICE_PIPELINE_MS: $_elapsedMs');
  }
}
