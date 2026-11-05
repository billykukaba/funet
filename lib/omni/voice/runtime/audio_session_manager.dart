enum AudioSessionStatus {
  inactive,
  active,
  interrupted,
}

/// Manages audio session lifecycle and external interruptions (call, other app).
class AudioSessionManager {
  AudioSessionStatus _status = AudioSessionStatus.inactive;
  var activateCount = 0;
  var deactivateCount = 0;
  var interruptCount = 0;
  var resumeCount = 0;

  AudioSessionStatus get status => _status;
  bool get isActive => _status == AudioSessionStatus.active;
  bool get isInterrupted => _status == AudioSessionStatus.interrupted;

  Future<void> activate() async {
    if (_status != AudioSessionStatus.active) {
      activateCount += 1;
    }
    _status = AudioSessionStatus.active;
  }

  Future<void> deactivate() async {
    if (_status != AudioSessionStatus.inactive) {
      deactivateCount += 1;
    }
    _status = AudioSessionStatus.inactive;
  }

  /// e.g. phone call / other app took audio focus.
  Future<void> notifyInterrupted() async {
    interruptCount += 1;
    _status = AudioSessionStatus.interrupted;
  }

  /// Resume after external interruption if session should continue.
  Future<bool> resume() async {
    if (_status != AudioSessionStatus.interrupted &&
        _status != AudioSessionStatus.inactive) {
      return true;
    }
    resumeCount += 1;
    _status = AudioSessionStatus.active;
    return true;
  }
}
