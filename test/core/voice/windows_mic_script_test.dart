import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/voice/omni_speech_platform_windows.dart';

void main() {
  test('windows capture records a wav and does not arm the hanging device recognizer', () {
    final script = buildWindowsMicScript();
    expect(script.contains('SetInputToDefaultAudioDevice'), isFalse);
    expect(script.contains('SetInputToWaveFile'), isTrue);
    expect(script.contains('record funetmic'), isTrue);
    expect(script.contains('FAULT absent'), isTrue);
  });
}
