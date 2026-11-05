// Fichier conditionnel Web uniquement (*_web.dart).
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster.dart';

FunetPhoneAlertPoster createPhoneAlertPoster() => _WebPhoneAlertPoster();

class _WebPhoneAlertPoster implements FunetPhoneAlertPoster {
  void Function(String id)? _onOpened;

  @override
  Future<void> prepare({required void Function(String id) onOpened}) async {
    _onOpened = onOpened;
  }

  @override
  Future<bool> post(FunetPhoneAlert shade) async {
    if (shade.privateBody != null) return false;
    try {
      var permission = html.Notification.permission;
      if (permission != 'granted') {
        permission = await html.Notification.requestPermission();
      }
      if (permission != 'granted') return false;
      final notification = html.Notification(
        shade.demonstration ? 'FUNET · démonstration' : shade.actorName,
        body: shade.publicLine,
      );
      notification.onClick.listen((_) => _onOpened?.call(shade.id));
      return true;
    } catch (_) {
      return false;
    }
  }
}
