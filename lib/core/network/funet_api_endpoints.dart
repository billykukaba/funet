import 'package:flutter/foundation.dart';

/// URL Jarvis Core — Web, Android émulateur, desktop, téléphone (LAN).
///
/// Port par défaut **8001** (lancement local `uvicorn` FUNET).
///
/// - Web sur `localhost` → `http://127.0.0.1:8001`
/// - Web via IP LAN (ex. téléphone → `http://192.168.x.x:8095`) → même host `:8001`
/// - Override : `--dart-define=JARVIS_API_BASE_URL=http://IP:8001`
abstract final class FunetApiEndpoints {
  static const _fromDefine = String.fromEnvironment(
    'JARVIS_API_BASE_URL',
    defaultValue: '',
  );

  /// Host LAN du PC (téléphone physique / tests réseau).
  /// Ex. `--dart-define=FUNET_LAN_HOST=192.168.213.160`
  static const _lanHost = String.fromEnvironment(
    'FUNET_LAN_HOST',
    defaultValue: '',
  );

  /// Port Jarvis Core (aligné sur le serveur local FUNET).
  static const jarvisPort = 8001;

  static String get jarvisBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;

    if (_lanHost.isNotEmpty) {
      return 'http://$_lanHost:$jarvisPort';
    }

    if (kIsWeb) {
      final host = Uri.base.host;
      if (host.isNotEmpty &&
          host != 'localhost' &&
          host != '127.0.0.1' &&
          host != '::1') {
        // Téléphone → http://192.168.x.x:8095 → Jarvis sur le même host :8001
        return 'http://$host:$jarvisPort';
      }
      return 'http://127.0.0.1:$jarvisPort';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Émulateur Android → machine hôte. Téléphone physique → FUNET_LAN_HOST.
        return 'http://10.0.2.2:$jarvisPort';
      case TargetPlatform.iOS:
        return 'http://127.0.0.1:$jarvisPort';
      default:
        return 'http://127.0.0.1:$jarvisPort';
    }
  }
}
