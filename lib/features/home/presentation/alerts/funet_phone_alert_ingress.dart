import 'package:flutter/material.dart';
import 'package:funet/features/home/presentation/alerts/funet_omni_alert_session_page.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster_resolve.dart';

/// Reçoit une alerte, la garde en mémoire, et demande son affichage système.
class FunetPhoneAlertIngress {
  FunetPhoneAlertIngress._();

  static GlobalKey<NavigatorState>? navigatorKey;
  static FunetPhoneAlertPoster poster = createPhoneAlertPoster();

  static final Map<String, FunetPhoneAlert> inbox = {};
  static final Set<String> postedIds = {};
  static String? pendingId;

  static Future<void> prepare() async {
    try {
      await poster.prepare(onOpened: openFromShade);
      flushPending();
    } catch (_) {}
  }

  static Future<FunetPhoneAlertDelivery> deliver(FunetPhoneAlert alert) async {
    if (postedIds.contains(alert.id)) {
      return const FunetPhoneAlertDelivery(posted: false, duplicate: true);
    }
    final shade = alert.shade;
    if (shade.privateBody != null) {
      return const FunetPhoneAlertDelivery(posted: false, duplicate: false);
    }
    inbox[alert.id] = alert;
    try {
      final posted = await poster.post(shade);
      if (posted) postedIds.add(alert.id);
      return FunetPhoneAlertDelivery(posted: posted, duplicate: false);
    } catch (_) {
      return const FunetPhoneAlertDelivery(posted: false, duplicate: false);
    }
  }

  static void openFromShade(String id) {
    final navigator = navigatorKey?.currentState;
    if (navigator == null) {
      pendingId = id;
      return;
    }
    pendingId = null;
    final alert = inbox[id];
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => alert == null
            ? const FunetOmniAlertUnavailablePage()
            : FunetOmniAlertSessionPage(alert: alert),
      ),
    );
  }

  static void flushPending() {
    final id = pendingId;
    if (id == null || navigatorKey?.currentState == null) return;
    openFromShade(id);
  }

  static void clearForTests() {
    inbox.clear();
    postedIds.clear();
    pendingId = null;
    navigatorKey = null;
    poster = createPhoneAlertPoster();
  }
}
