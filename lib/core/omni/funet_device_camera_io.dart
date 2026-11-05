import 'dart:io';

import 'package:funet/core/omni/funet_device_camera.dart';
import 'package:funet/core/omni/funet_device_camera_windows.dart' as windows;

/// Android and iOS keep the declared camera permission, but this build has no
/// capture implementation there. It reports the camera as absent instead of
/// pretending a preview exists.
class UnavailableFunetCamera implements FunetDeviceCamera {
  @override
  bool get isOpen => false;

  @override
  Future<FunetCameraFrame> capture() async {
    return const FunetCameraFrame(fault: 'absent');
  }

  @override
  Future<void> stop() async {}
}

FunetDeviceCamera createFunetDeviceCamera() {
  if (Platform.isWindows) return windows.WindowsFunetCamera();
  return UnavailableFunetCamera();
}
