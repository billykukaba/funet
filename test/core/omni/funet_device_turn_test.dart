import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/funet_device_turn.dart';
import 'package:funet/core/voice/omni_speech_platform.dart';

/// Simulated capture results. No microphone is opened.
void main() {
  test('a granted utterance does not ask the server to listen', () {
    const turn = FunetDeviceTurn(text: 'Bonjour.', kind: 'audio');
    final payload = turn.payload(userId: 'local-user');
    expect(turn.opensServerMicrophone, isFalse);
    expect(payload['listen'], isFalse);
    expect(payload['source'], 'funet_microphone');
    expect(payload['text'], 'Bonjour.');
    expect(payload['user_id'], 'local-user');
    expect(payload.containsKey('audio'), isFalse);
  });

  test('permission denied stays on the device', () {
    expect(
      classifyCapture(const ListenSessionResult(
        permissionDenied: true,
        fault: 'denied',
        sessionEnd: ListenSessionEnd.error,
      )),
      FunetCapture.denied,
    );
  });

  test('a missing microphone is not treated as a refusal', () {
    expect(
      classifyCapture(const ListenSessionResult(
        permissionDenied: true,
        fault: 'absent',
        sessionEnd: ListenSessionEnd.error,
      )),
      FunetCapture.absent,
    );
  });

  test('capture can start from a recognized phrase', () {
    expect(
      classifyCapture(const ListenSessionResult(
        text: 'Bonjour.',
        sessionEnd: ListenSessionEnd.utterance,
      )),
      FunetCapture.ready,
    );
  });

  test('manual stop cancels the capture', () {
    expect(
      classifyCapture(const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled)),
      FunetCapture.cancelled,
    );
  });

  test('silence does not open a turn', () {
    expect(
      classifyCapture(const ListenSessionResult(sessionEnd: ListenSessionEnd.idle)),
      FunetCapture.empty,
    );
  });

  test('a capture error is distinct from a refusal', () {
    expect(
      classifyCapture(const ListenSessionResult(
        fault: 'error',
        sessionEnd: ListenSessionEnd.error,
      )),
      FunetCapture.failed,
    );
  });

  test('a video turn still does not listen or watch on the server', () {
    final turn = const FunetDeviceTurn(text: 'Bonjour.', kind: 'video');
    final payload = turn.payload(userId: 'ada');
    expect(turn.opensServerMicrophone, isFalse);
    expect(turn.opensServerCamera, isFalse);
    expect(payload['listen'], isFalse);
    expect(payload['watch'], isFalse);
    expect(payload['camera_authorized'], isTrue);
  });
}
