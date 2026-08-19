enum MicrophonePermissionStatus {
  unknown,
  granted,
  denied,
}

class MicrophoneOpenResult {
  const MicrophoneOpenResult({
    required this.success,
    this.errorCode,
    this.message = '',
  });

  final bool success;
  final String? errorCode;
  final String message;

  factory MicrophoneOpenResult.ok() =>
      const MicrophoneOpenResult(success: true);

  factory MicrophoneOpenResult.fail(String code, String message) {
    return MicrophoneOpenResult(
      success: false,
      errorCode: code,
      message: message,
    );
  }
}

class MicrophoneRecoveryResult {
  const MicrophoneRecoveryResult({
    required this.recovered,
    required this.userMessage,
    this.errorCode,
  });

  final bool recovered;
  final String userMessage;
  final String? errorCode;
}

/// Opens/closes mic only when needed — permission aware.
class MicrophoneManager {
  MicrophoneManager({
    MicrophonePermissionStatus initialPermission =
        MicrophonePermissionStatus.granted,
    bool simulateHardwareFailure = false,
  })  : _permission = initialPermission,
        _simulateHardwareFailure = simulateHardwareFailure;

  MicrophonePermissionStatus _permission;
  bool _open = false;
  bool _simulateHardwareFailure;
  var openCount = 0;
  var closeCount = 0;
  var recoverAttempts = 0;

  bool get isOpen => _open;
  MicrophonePermissionStatus get permission => _permission;
  bool get hasPermission =>
      _permission == MicrophonePermissionStatus.granted;

  /// Test/helper: force next open to fail (mic loss).
  void simulateLoss({bool enabled = true}) {
    _simulateHardwareFailure = enabled;
    if (enabled && _open) {
      _open = false;
    }
  }

  void setPermission(MicrophonePermissionStatus status) {
    _permission = status;
  }

  Future<MicrophoneOpenResult> open() async {
    if (!hasPermission) {
      return MicrophoneOpenResult.fail(
        'permission_denied',
        'Autorisez le microphone pour parler à Jarvis (Web / Android).',
      );
    }
    if (_simulateHardwareFailure) {
      _open = false;
      return MicrophoneOpenResult.fail(
        'microphone_unavailable',
        'Microphone indisponible. Tentative de récupération…',
      );
    }
    if (!_open) {
      openCount += 1;
      _open = true;
    }
    return MicrophoneOpenResult.ok();
  }

  Future<void> close() async {
    if (_open) {
      closeCount += 1;
      _open = false;
    }
  }

  /// Detect loss + attempt clean recovery (re-open if permitted).
  Future<MicrophoneRecoveryResult> recoverFromLoss() async {
    recoverAttempts += 1;
    _open = false;

    if (!hasPermission) {
      return const MicrophoneRecoveryResult(
        recovered: false,
        errorCode: 'permission_denied',
        userMessage:
            'Micro perdu et permission absente. Réactivez le microphone dans les réglages.',
      );
    }

    // Clear transient failure for recovery attempt.
    _simulateHardwareFailure = false;
    final opened = await open();
    if (opened.success) {
      return const MicrophoneRecoveryResult(
        recovered: true,
        userMessage: 'Microphone rétabli. Vous pouvez reprendre.',
      );
    }

    return MicrophoneRecoveryResult(
      recovered: false,
      errorCode: opened.errorCode ?? 'recovery_failed',
      userMessage:
          'Impossible de rétablir le microphone. ${opened.message}',
    );
  }
}
