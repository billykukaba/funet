// Web-only camera. Loaded when dart.library.html is present.
// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:funet/core/omni/funet_device_camera.dart';

/// Browser camera of the machine running FUNET. Tracks stop on [stop].
class WebFunetCamera implements FunetDeviceCamera {
  html.MediaStream? _stream;
  bool _open = false;

  @override
  bool get isOpen => _open;

  @override
  Future<FunetCameraFrame> capture() async {
    try {
      _stream ??= await html.window.navigator.mediaDevices!.getUserMedia({
        'video': true,
        'audio': false,
      });
      _open = true;
      final video = html.VideoElement()
        ..autoplay = true
        ..muted = true
        ..srcObject = _stream;
      await video.onLoadedMetadata.first.timeout(const Duration(seconds: 5));
      final canvas = html.CanvasElement(width: 320, height: 240);
      canvas.context2D.drawImageScaled(video, 0, 0, 320, 240);
      final url = canvas.toDataUrl('image/jpeg', 0.7);
      final encoded = url.split(',').last;
      final bytes = Uint8List.fromList(base64Decode(encoded));
      if (bytes.length < 32) return const FunetCameraFrame(fault: 'absent');
      return FunetCameraFrame(bytes: bytes);
    } catch (error) {
      final name = error.toString().toLowerCase();
      final denied = name.contains('notallowed') || name.contains('permission');
      _open = false;
      return FunetCameraFrame(fault: denied ? 'denied' : 'absent', permissionDenied: denied);
    }
  }

  @override
  Future<void> stop() async {
    final stream = _stream;
    _stream = null;
    _open = false;
    if (stream == null) return;
    for (final track in stream.getTracks()) {
      track.stop();
    }
  }
}

FunetDeviceCamera createFunetDeviceCamera() => WebFunetCamera();
