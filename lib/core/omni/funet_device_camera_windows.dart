import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:funet/core/omni/funet_device_camera.dart';

/// Windows camera of the FUNET machine.
///
/// Frames are grabbed here, resized in memory, and the temporary bitmap is
/// deleted before the next frame. The Python server is not asked to open a camera.
class WindowsFunetCamera implements FunetDeviceCamera {
  Process? _process;
  Directory? _folder;
  bool _open = false;
  final List<String> _ready = [];
  final List<Completer<String>> _waiters = [];

  @override
  bool get isOpen => _open;

  @override
  Future<FunetCameraFrame> capture() async {
    final started = await _ensure();
    if (started != null) return started;
    final process = _process;
    if (process == null) {
      return const FunetCameraFrame(fault: 'absent');
    }
    process.stdin.writeln('FRAME');
    try {
      final line = await _nextLine().timeout(const Duration(seconds: 8));
      if (line.startsWith('FAULT ')) {
        final fault = line.substring(6).trim();
        return FunetCameraFrame(
          fault: fault == 'denied' ? 'denied' : 'absent',
          permissionDenied: fault == 'denied',
        );
      }
      if (!line.startsWith('FRAME ')) {
        return const FunetCameraFrame(fault: 'error');
      }
      final bytes = base64Decode(line.substring(6).trim());
      if (bytes.length < 32) return const FunetCameraFrame(fault: 'absent');
      return FunetCameraFrame(bytes: Uint8List.fromList(bytes));
    } on TimeoutException {
      return const FunetCameraFrame(fault: 'error');
    }
  }

  Future<FunetCameraFrame?> _ensure() async {
    if (_process != null) return null;
    final folder = await Directory.systemTemp.createTemp('funet-cam-');
    _folder = folder;
    final script = File('${folder.path}${Platform.pathSeparator}camera.ps1');
    await script.writeAsString(buildWindowsCameraScript());
    final frame = File('${folder.path}${Platform.pathSeparator}frame.bmp');
    final process = await Process.start(
      'powershell',
      ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', script.path],
      environment: {
        ...Platform.environment,
        'FUNET_FRAME': frame.path,
      },
    );
    _process = process;
    process.stdout.transform(const SystemEncoding().decoder).transform(const LineSplitter()).listen(_push);
    process.stderr.drain<void>();
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    try {
      while (DateTime.now().isBefore(deadline)) {
        final line = await _nextLine().timeout(deadline.difference(DateTime.now()));
        if (line == 'READY') {
          _open = true;
          return null;
        }
        if (line.startsWith('FAULT ')) {
          await stop();
          final fault = line.substring(6).trim();
          return FunetCameraFrame(fault: fault == 'denied' ? 'denied' : 'absent', permissionDenied: fault == 'denied');
        }
      }
      await stop();
      return const FunetCameraFrame(fault: 'error');
    } on TimeoutException {
      await stop();
      return const FunetCameraFrame(fault: 'error');
    }
  }

  void _push(String line) {
    final text = line.trim();
    if (text.isEmpty) return;
    if (_waiters.isNotEmpty) {
      _waiters.removeAt(0).complete(text);
      return;
    }
    _ready.add(text);
  }

  Future<String> _nextLine() {
    if (_ready.isNotEmpty) return Future<String>.value(_ready.removeAt(0));
    final waiter = Completer<String>();
    _waiters.add(waiter);
    return waiter.future;
  }

  @override
  Future<void> stop() async {
    final process = _process;
    final folder = _folder;
    _open = false;
    _process = null;
    _folder = null;
    if (process != null) {
      try {
        process.stdin.writeln('STOP');
      } catch (_) {}
      try {
        await process.exitCode.timeout(const Duration(seconds: 4), onTimeout: () {
          process.kill();
          return -1;
        });
      } catch (_) {
        process.kill();
      }
    }
    for (final waiter in _waiters) {
      if (!waiter.isCompleted) waiter.complete('FAULT absent');
    }
    _waiters.clear();
    _ready.clear();
    try {
      if (folder != null && folder.existsSync()) folder.deleteSync(recursive: true);
    } catch (_) {}
  }
}

/// The capture window is closed with WM_CAP_STOP before it is destroyed.
/// The bitmap path arrives through the environment and is removed each frame.
String buildWindowsCameraScript() {
  return r'''
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class FunetCap {
  [DllImport("avicap32.dll", CharSet = CharSet.Unicode)]
  public static extern IntPtr capCreateCaptureWindow(string n, int s, int x, int y, int w, int h, IntPtr p, int id);
  [DllImport("user32.dll")]
  public static extern IntPtr GetDesktopWindow();
  [DllImport("user32.dll")]
  public static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, IntPtr l);
  [DllImport("user32.dll", EntryPoint = "SendMessageA", CharSet = CharSet.Ansi)]
  public static extern IntPtr SendMessageA(IntPtr h, int m, IntPtr w, string l);
  [DllImport("user32.dll")]
  public static extern bool DestroyWindow(IntPtr h);
}
"@
$bmp = $env:FUNET_FRAME
$script:hwnd = [IntPtr]::Zero
function Close-FunetCap {
  if ($script:hwnd -eq [IntPtr]::Zero) { return }
  try { [FunetCap]::SendMessage($script:hwnd, 0x444, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null } catch {}
  try { [FunetCap]::SendMessage($script:hwnd, 0x40B, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null } catch {}
  try { [FunetCap]::DestroyWindow($script:hwnd) | Out-Null } catch {}
}
try {
  $script:hwnd = [FunetCap]::capCreateCaptureWindow('funetcam', 0, 0, 0, 320, 240, [FunetCap]::GetDesktopWindow(), 0)
  if ($script:hwnd -eq [IntPtr]::Zero) { [Console]::Out.WriteLine('FAULT absent'); exit 2 }
  $connected = [FunetCap]::SendMessage($script:hwnd, 0x40A, [IntPtr]::Zero, [IntPtr]::Zero)
  if ($connected -eq [IntPtr]::Zero) { [Console]::Out.WriteLine('FAULT absent'); exit 2 }
  [Console]::Out.WriteLine('READY')
  [Console]::Out.Flush()
  while ($true) {
    $command = [Console]::In.ReadLine()
    if ([string]::IsNullOrWhiteSpace($command) -or $command -eq 'STOP') { break }
    if ($command -ne 'FRAME') { continue }
    [FunetCap]::SendMessage($script:hwnd, 0x43C, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null
    Start-Sleep -Milliseconds 200
    $saved = [FunetCap]::SendMessageA($script:hwnd, 0x419, [IntPtr]::Zero, $bmp)
    if ($saved -eq [IntPtr]::Zero -or -not (Test-Path $bmp)) { [Console]::Out.WriteLine('FAULT absent'); continue }
    $raw = [IO.File]::ReadAllBytes($bmp)
    Remove-Item $bmp -Force -ErrorAction SilentlyContinue
    $stream = New-Object IO.MemoryStream(,$raw)
    $image = [System.Drawing.Image]::FromStream($stream)
    $small = New-Object System.Drawing.Bitmap 320, 240
    $graphics = [System.Drawing.Graphics]::FromImage($small)
    $graphics.DrawImage($image, 0, 0, 320, 240)
    $graphics.Dispose()
    $image.Dispose()
    $stream.Dispose()
    $jpeg = New-Object IO.MemoryStream
    $small.Save($jpeg, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $small.Dispose()
    $payload = [Convert]::ToBase64String($jpeg.ToArray())
    $jpeg.Dispose()
    [Console]::Out.WriteLine('FRAME ' + $payload)
    [Console]::Out.Flush()
  }
} catch {
  [Console]::Out.WriteLine('FAULT absent')
} finally {
  Close-FunetCap
  if ($bmp -and (Test-Path $bmp)) { Remove-Item $bmp -Force -ErrorAction SilentlyContinue }
  [Console]::Out.WriteLine('CLOSED')
}
''';
}
