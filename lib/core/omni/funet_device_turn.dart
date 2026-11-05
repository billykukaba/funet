import 'package:funet/core/voice/omni_speech_platform.dart';

/// One spoken turn captured on the FUNET device.
///
/// The payload never asks the Python server to open its own microphone or
/// camera. Device stills travel as [image] on the HTTP client, not via [watch].
class FunetDeviceTurn {
  const FunetDeviceTurn({required this.text, required this.kind});

  final String text;
  final String kind;

  bool get opensServerMicrophone => false;

  bool get opensServerCamera => false;

  Map<String, Object> payload({required String userId}) {
    return {
      'user_id': userId,
      'kind': kind,
      'mic_authorized': true,
      'camera_authorized': kind == 'video',
      'text': text,
      'source': 'funet_microphone',
      'listen': opensServerMicrophone,
      'watch': opensServerCamera,
    };
  }
}

enum FunetCapture { ready, denied, absent, failed, empty, cancelled }

/// Maps a listen result. [FunetCapture.absent] wins when the platform says so,
/// even if permission is also marked denied to stop an automatic retry.
FunetCapture classifyCapture(ListenSessionResult result) {
  if (result.fault == 'absent') return FunetCapture.absent;
  if (result.permissionDenied || result.fault == 'denied') return FunetCapture.denied;
  if (result.sessionEnd == ListenSessionEnd.cancelled) return FunetCapture.cancelled;
  if (result.sessionEnd == ListenSessionEnd.error || result.fault == 'error') {
    return FunetCapture.failed;
  }
  if (!result.hasText) return FunetCapture.empty;
  return FunetCapture.ready;
}
