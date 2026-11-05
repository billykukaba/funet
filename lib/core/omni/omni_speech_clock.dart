import 'package:flutter/foundation.dart';

/// One mouth shape at a time offset from the start of the WAV.
class OmniVisemeCue {
  const OmniVisemeCue({required this.tMs, required this.viseme});

  final double tMs;
  final String viseme;
}

/// Mouth clock driven only by the audio player's position.
///
/// A late or skipped position jumps to the cue at that time. An old token
/// after [interrupt] or [arm] is ignored, so a previous schedule cannot continue.
class OmniSpeechClock extends ChangeNotifier {
  List<OmniVisemeCue> _cues = const [];
  Duration? _duration;
  bool _playing = false;
  bool _started = false;
  bool _finished = false;
  bool _interrupted = false;
  bool _armed = false;
  int _token = 0;
  String _viseme = '';

  int get token => _token;
  String get viseme => _viseme;
  bool get playing => _playing;
  bool get started => _started;
  bool get finished => _finished;
  bool get interrupted => _interrupted;
  bool get holdsMouth => _armed || _started || _finished || _interrupted;

  void arm(List<OmniVisemeCue> cues, {Duration? duration}) {
    _token++;
    _cues = List<OmniVisemeCue>.unmodifiable(cues);
    _duration = duration != null && duration > Duration.zero ? duration : null;
    _playing = false;
    _started = false;
    _finished = false;
    _interrupted = false;
    _armed = true;
    _viseme = '';
    notifyListeners();
  }

  void onPosition(Duration position, {required int token}) {
    if (!_armed || token != _token || _interrupted || _finished) return;
    final next = visemeAt(_cues, position, duration: _duration);
    final changed = !_started || next != _viseme;
    _started = true;
    _playing = true;
    if (!changed) return;
    _viseme = next;
    notifyListeners();
  }

  void onCompleted({required int token}) {
    if (!_armed || token != _token || _interrupted) return;
    _playing = false;
    _finished = true;
    _started = true;
    if (_viseme.isEmpty && _cues.isEmpty) {
      notifyListeners();
      return;
    }
    _viseme = '';
    notifyListeners();
  }

  void interrupt() {
    _token++;
    _playing = false;
    _started = false;
    _finished = false;
    _interrupted = true;
    _cues = const [];
    _duration = null;
    _armed = false;
    _viseme = '';
    notifyListeners();
  }
}

/// Latest cue whose [OmniVisemeCue.tMs] is not after [position].
///
/// An empty schedule, a position before the first cue, or a position at the
/// end of the WAV returns a closed mouth.
String visemeAt(
  List<OmniVisemeCue> cues,
  Duration position, {
  Duration? duration,
}) {
  if (cues.isEmpty) return '';
  if (duration != null && position >= duration) return '';
  final ms = position.inMicroseconds / 1000.0;
  OmniVisemeCue? chosen;
  for (final cue in cues) {
    if (cue.tMs <= ms) {
      chosen = cue;
    } else {
      break;
    }
  }
  return chosen?.viseme ?? '';
}
