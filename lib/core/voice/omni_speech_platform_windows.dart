import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:funet/core/voice/omni_speech_platform.dart';

/// Windows speech capture for the FUNET process.
///
/// The microphone is opened here, on the machine running FUNET. Recognition
/// reads the temporary WAV with SetInputToWaveFile. The Python server is not
/// asked to open its own microphone. The WAV is deleted before this returns.
class WindowsSpeechPlatform implements OmniSpeechPlatform {
  Process? _process;
  Directory? _folder;
  bool _listening = false;
  bool _permissionDenied = false;
  String _fault = '';
  Completer<ListenSessionResult>? _pending;

  @override
  Future<bool> initialize() async => _fault != 'absent';

  @override
  bool get isReady => _fault != 'absent';

  @override
  bool get permissionDenied => _permissionDenied;

  @override
  String get captureFault => _fault;

  @override
  bool get isListening => _listening;

  @override
  Future<ListenSessionResult> listenForUtterance({
    Duration silenceAfterSpeech = const Duration(milliseconds: 1000),
    Duration listenFor = const Duration(seconds: 8),
    String localeId = 'fr_FR',
    bool Function()? shouldContinue,
    OnSpeechDetected? onSpeechDetected,
  }) async {
    if (_listening) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.busy);
    }
    if (shouldContinue != null && !shouldContinue()) {
      return const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled);
    }
    _listening = true;
    final pending = Completer<ListenSessionResult>();
    _pending = pending;
    final folder = await Directory.systemTemp.createTemp('funet-mic-');
    _folder = folder;
    final wav = File('${folder.path}${Platform.pathSeparator}utterance.wav');
    final script = File('${folder.path}${Platform.pathSeparator}listen.ps1');
    final listenMs = listenFor.inMilliseconds.clamp(1200, 8000);
    await script.writeAsString(buildWindowsMicScript());
    try {
      final process = await Process.start(
        'powershell',
        [
          '-NoProfile',
          '-ExecutionPolicy',
          'Bypass',
          '-File',
          script.path,
        ],
        environment: {
          ...Platform.environment,
          'FUNET_WAV': wav.path,
          'FUNET_MS': '$listenMs',
          'FUNET_CULTURE': localeId.replaceAll('_', '-'),
        },
      );
      _process = process;
      final output = StringBuffer();
      final errors = StringBuffer();
      process.stdout.transform(const SystemEncoding().decoder).listen(output.write);
      process.stderr.transform(const SystemEncoding().decoder).listen(errors.write);
      final exit = process.exitCode.timeout(
        Duration(milliseconds: listenMs + 30000),
        onTimeout: () {
          process.kill();
          return -1;
        },
      );
      final code = await exit;
      Uint8List? wavBytes;
      if (wav.existsSync()) {
        final read = await wav.readAsBytes();
        if (read.length >= 44 && read.length <= 1500000) wavBytes = read;
      }
      if (!pending.isCompleted) {
        pending.complete(_resultFromOutput(output.toString(), errors.toString(), code, wavBytes));
      }
      return pending.future;
    } catch (_) {
      _fault = 'error';
      return const ListenSessionResult(
        sessionEnd: ListenSessionEnd.error,
        fault: 'error',
        endedUnexpectedly: true,
      );
    } finally {
      _process = null;
      _pending = null;
      _listening = false;
      try {
        if (folder.existsSync()) folder.deleteSync(recursive: true);
      } catch (_) {}
      if (identical(_folder, folder)) _folder = null;
    }
  }

  ListenSessionResult _resultFromOutput(String output, String errors, int code, Uint8List? wavBytes) {
    final line = output.trim().split(RegExp(r'\r?\n')).map((item) => item.trim()).where((item) => item.isNotEmpty).toList();
    final text = line.isEmpty ? '' : line.last;
    if (text.startsWith('FAULT ')) {
      final fault = text.substring(6).trim();
      _fault = fault == 'denied' ? 'denied' : fault == 'absent' ? 'absent' : 'error';
      _permissionDenied = _fault == 'denied' || _fault == 'absent';
      return ListenSessionResult(
        permissionDenied: _permissionDenied,
        sessionEnd: ListenSessionEnd.error,
        fault: _fault,
        endedUnexpectedly: true,
        capturedWav: wavBytes,
      );
    }
    if (code == -1 && (text.isEmpty || text == 'EMPTY')) {
      _fault = 'error';
      return ListenSessionResult(
        sessionEnd: ListenSessionEnd.cancelled,
        fault: 'error',
        capturedWav: wavBytes,
      );
    }
    if (text.isEmpty || text == 'EMPTY') {
      return ListenSessionResult(sessionEnd: ListenSessionEnd.idle, capturedWav: wavBytes);
    }
    return ListenSessionResult(
      text: text,
      sessionEnd: ListenSessionEnd.utterance,
      capturedWav: wavBytes,
    );
  }

  @override
  Future<void> stop() async {
    final pending = _pending;
    _listening = false;
    _process?.kill();
    _process = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete(const ListenSessionResult(sessionEnd: ListenSessionEnd.cancelled));
    }
  }
}

/// Recording uses the FUNET machine microphone. Recognition reads that WAV.
/// Paths arrive through the process environment so this text stays Dart-safe.
/// It does not call SetInputToDefaultAudioDevice, which can wait forever.
String buildWindowsMicScript() {
  return r'''
$ErrorActionPreference = 'Stop'
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class FunetMci {
  [DllImport("winmm.dll", CharSet = CharSet.Unicode)]
  public static extern int mciSendString(string command, StringBuilder buffer, int bufferSize, IntPtr hwnd);
}
"@
function Invoke-FunetMci([string] $command) {
  $buffer = New-Object System.Text.StringBuilder 512
  $code = [FunetMci]::mciSendString($command, $buffer, $buffer.Capacity, [IntPtr]::Zero)
  if ($code -ne 0) { throw "mci $code $command" }
}
$wav = $env:FUNET_WAV
$listenMs = [int]$env:FUNET_MS
try {
  Invoke-FunetMci 'open new type waveaudio alias funetmic'
  Invoke-FunetMci 'record funetmic'
  Start-Sleep -Milliseconds $listenMs
  Invoke-FunetMci 'stop funetmic'
  Invoke-FunetMci ('save funetmic "' + $wav + '"')
  Invoke-FunetMci 'close funetmic'
} catch {
  try { Invoke-FunetMci 'close funetmic' } catch {}
  Write-Output 'FAULT absent'
  exit 2
}
try {
  Add-Type -AssemblyName System.Speech
  $culture = [System.Globalization.CultureInfo]::GetCultureInfo($env:FUNET_CULTURE)
  $engine = New-Object System.Speech.Recognition.SpeechRecognitionEngine($culture)
  $engine.SetInputToWaveFile($wav)
  $engine.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar))
  $heard = $engine.Recognize([TimeSpan]::FromSeconds(8))
  if ($null -eq $heard -or [string]::IsNullOrWhiteSpace($heard.Text)) { Write-Output 'EMPTY' } else { Write-Output $heard.Text }
} catch {
  Write-Output 'FAULT error'
  exit 3
}
''';
}
