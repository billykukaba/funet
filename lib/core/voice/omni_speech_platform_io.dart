import 'dart:io';

import 'package:funet/core/voice/omni_speech_platform.dart';
import 'package:funet/core/voice/omni_speech_platform_stub.dart' as mobile;
import 'package:funet/core/voice/omni_speech_platform_windows.dart' as windows;

/// Non-web speech. Windows uses the FUNET microphone directly because
/// speech_to_text 6.6.2 has no Windows implementation.
OmniSpeechPlatform createOmniSpeechPlatform() {
  if (Platform.isWindows) return windows.WindowsSpeechPlatform();
  return mobile.OmniSpeechPlatformImpl();
}
