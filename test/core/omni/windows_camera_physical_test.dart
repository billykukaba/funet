import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/funet_device_camera_windows.dart';

/// Opens the camera of this Windows machine, reads one JPEG, then closes it.
void main() {
  test('the FUNET windows camera returns one jpeg and then closes', () async {
    final camera = WindowsFunetCamera();
    try {
      final frame = await camera.capture();
      // ignore: avoid_print
      print('CAMERA fault=${frame.fault} bytes=${frame.bytes?.length ?? 0}');
      expect(frame.fault, isNot('denied'));
      expect(frame.opened, isTrue);
      expect(frame.bytes![0], 0xFF);
      expect(frame.bytes![1], 0xD8);
      expect(frame.bytes!.length, greaterThan(500));
    } finally {
      await camera.stop();
    }
    expect(camera.isOpen, isFalse);
  }, timeout: const Timeout(Duration(seconds: 40)));
}
