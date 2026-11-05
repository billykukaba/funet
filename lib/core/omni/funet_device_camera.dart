import 'dart:typed_data';

/// One still from the camera of the device running FUNET.
class FunetCameraFrame {
  const FunetCameraFrame({
    this.bytes,
    this.fault = '',
    this.permissionDenied = false,
  });

  final Uint8List? bytes;
  final String fault;
  final bool permissionDenied;

  bool get opened => bytes != null && bytes!.isNotEmpty;
}

/// Opens the FUNET device camera. It does not ask the Python server to watch.
abstract class FunetDeviceCamera {
  bool get isOpen;

  Future<FunetCameraFrame> capture();

  Future<void> stop();
}
