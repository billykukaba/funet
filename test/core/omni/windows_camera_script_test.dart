import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/funet_device_camera_windows.dart';

void main() {
  test('the windows camera script grabs a frame and deletes it', () {
    final script = buildWindowsCameraScript();
    expect(script, contains('capCreateCaptureWindow'));
    expect(script, contains('0x444'));
    expect(script, contains('FAULT absent'));
    expect(script, contains('FUNET_FRAME'));
    expect(script, contains('Remove-Item'));
    expect(script, isNot(contains('SetInputToDefaultAudioDevice')));
    expect(script.toLowerCase(), isNot(contains('documents')));
  });
}
