import 'package:flutter/foundation.dart';

/// URL Jarvis Core — compatible Web, émulateur Android et desktop.
///
/// Téléphone physique : passer `--dart-define=JARVIS_API_BASE_URL=http://IP_LAN:8000`
/// (localhost / 10.0.2.2 ne marchent pas hors émulateur).
abstract final class FunetApiEndpoints {
  static const _fromDefine = String.fromEnvironment(
    'JARVIS_API_BASE_URL',
    defaultValue: '',
  );

  static String get jarvisBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;
    if (kIsWeb) return 'http://localhost:8000';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Émulateur Android → machine hôte.
        return 'http://10.0.2.2:8000';
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:8000';
      default:
        return 'http://localhost:8000';
    }
  }
}
