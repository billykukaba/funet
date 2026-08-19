import 'dart:async';

import 'package:flutter/foundation.dart';

/// Session vidéo Home partagée — une seule vidéo « active » à la fois.
///
/// Lecture simulée contrôlable (play / pause / seek) tant qu’il n’y a pas
/// de player média natif dans FUNET. L’autoplay suit le focus visible.
class FunetActiveVideoController extends ChangeNotifier {
  FunetActiveVideoController._();

  static final FunetActiveVideoController instance =
      FunetActiveVideoController._();

  static const double activateThreshold = 0.52;
  static const double deactivateThreshold = 0.28;

  final Map<String, double> _visibility = {};
  final Set<VoidCallback> _scanners = {};

  String? _activeId;
  bool _playing = false;
  bool _userPaused = false;
  double _progress = 0;
  Duration _duration = const Duration(seconds: 28);
  Timer? _ticker;

  String? get activeId => _activeId;
  bool get playing => _playing;
  bool get userPaused => _userPaused;
  double get progress => _progress;
  Duration get duration => _duration;

  bool isActive(String id) => _activeId == id;

  void registerScanner(VoidCallback scan) => _scanners.add(scan);

  void unregisterScanner(VoidCallback scan) => _scanners.remove(scan);

  /// Demande un recalcul de visibilité (scroll Home / rails).
  void requestVisibilityScan() {
    for (final scan in List<VoidCallback>.from(_scanners)) {
      scan();
    }
  }

  void reportVisibility(String id, double fraction) {
    final clamped = fraction.clamp(0.0, 1.0);
    if (clamped <= 0.01) {
      _visibility.remove(id);
    } else {
      _visibility[id] = clamped;
    }
    _electActive();
  }

  void unregister(String id) {
    _visibility.remove(id);
    if (_activeId == id) {
      _activeId = null;
      _stopTicker();
      _playing = false;
      _progress = 0;
      _userPaused = false;
      notifyListeners();
    } else {
      _electActive();
    }
  }

  void _electActive() {
    String? bestId;
    var best = 0.0;
    _visibility.forEach((id, f) {
      if (f > best) {
        best = f;
        bestId = id;
      }
    });

    if (bestId == null || best < deactivateThreshold) {
      if (_activeId != null) {
        _activeId = null;
        _stopTicker();
        _playing = false;
        notifyListeners();
      }
      return;
    }

    if (bestId == _activeId) {
      if (!_playing && !_userPaused && best >= activateThreshold) {
        play();
      }
      return;
    }

    if (best < activateThreshold) return;

    _activeId = bestId;
    _userPaused = false;
    _progress = 0;
    _playing = true;
    _ensureTicker();
    notifyListeners();
  }

  void play() {
    if (_activeId == null) return;
    _userPaused = false;
    if (_progress >= 0.995) _progress = 0;
    _playing = true;
    _ensureTicker();
    notifyListeners();
  }

  void pause({bool fromUser = false}) {
    if (fromUser) _userPaused = true;
    _playing = false;
    _stopTicker();
    notifyListeners();
  }

  void togglePlayPause() {
    if (_playing) {
      pause(fromUser: true);
    } else {
      play();
    }
  }

  void seek(double value) {
    _progress = value.clamp(0.0, 1.0);
    if (_progress >= 0.995) {
      _playing = false;
      _stopTicker();
    } else if (!_userPaused && _activeId != null) {
      _playing = true;
      _ensureTicker();
    }
    notifyListeners();
  }

  void setDuration(Duration duration) {
    if (duration.inMilliseconds <= 0) return;
    _duration = duration;
  }

  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_playing || _activeId == null) return;
      final step = 50 / _duration.inMilliseconds;
      final next = _progress + step;
      if (next >= 1) {
        _progress = 1;
        _playing = false;
        _stopTicker();
        // Boucle douce pour l’autoplay Home.
        Future<void>.delayed(const Duration(milliseconds: 280), () {
          if (_activeId != null && !_userPaused) {
            _progress = 0;
            _playing = true;
            _ensureTicker();
            notifyListeners();
          }
        });
      } else {
        _progress = next;
      }
      notifyListeners();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
}
