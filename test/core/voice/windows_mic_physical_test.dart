import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/voice/omni_speech_platform.dart';
import 'package:funet/core/voice/omni_speech_platform_windows.dart';

/// Physical test. It opens the default microphone of this Windows machine
/// from the FUNET speech platform and plays a sentence on the speakers.
void main() {
  test('the FUNET windows microphone records and recognizes speech', () async {
    final platform = WindowsSpeechPlatform();
    final pending = platform.listenForUtterance(
      listenFor: const Duration(seconds: 7),
      localeId: 'fr_FR',
    );
    // The capture script compiles its recorder before the microphone opens.
    // The sentence is spoken only after that window has started.
    await Future<void>.delayed(const Duration(seconds: 3));
    final speaker = await Process.start('powershell', [
      '-NoProfile',
      '-Command',
      "Add-Type -AssemblyName System.Speech; "
          "\$speaker = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
          "\$speaker.Volume = 100; "
          "\$speaker.Rate = -2; "
          "try { \$speaker.SelectVoiceByHints([System.Speech.Synthesis.VoiceGender]::Female, [System.Speech.Synthesis.VoiceAge]::Adult, 0, [System.Globalization.CultureInfo]::GetCultureInfo('fr-FR')) } catch {} "
          "\$speaker.Speak('Bonjour. Bonjour.')",
    ]);
    final result = await pending;
    await speaker.exitCode.timeout(const Duration(seconds: 20));
    // ignore: avoid_print
    print('PHYSICAL session=${result.sessionEnd.name} fault=${result.fault} text=${result.text}');
    expect(result.fault, isNot('absent'), reason: 'The FUNET microphone did not open.');
    expect(result.sessionEnd, isNot(ListenSessionEnd.error));
    expect(result.text, isNotNull);
    expect(result.text!.toLowerCase(), contains('bonjour'));
  }, timeout: const Timeout(Duration(seconds: 60)));
}
