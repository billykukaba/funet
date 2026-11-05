import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster.dart';

FunetPhoneAlertPoster createPhoneAlertPoster() => _IoPhoneAlertPoster();

class _IoPhoneAlertPoster implements FunetPhoneAlertPoster {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  var _ready = false;
  void Function(String id)? _onOpened;

  @override
  Future<void> prepare({required void Function(String id) onOpened}) async {
    _onOpened = onOpened;
    if (_ready) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onOpened(payload);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) &&
        payload != null &&
        payload.isNotEmpty) {
      onOpened(payload);
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  @override
  Future<bool> post(FunetPhoneAlert shade) async {
    if (shade.privateBody != null) return false;
    try {
      if (!_ready) {
        await prepare(onOpened: _onOpened ?? (_) {});
      }
      final title =
          shade.demonstration ? 'FUNET · démonstration' : shade.actorName;
      await _plugin.show(
        shade.id.hashCode & 0x7fffffff,
        title,
        shade.publicLine,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'funet_alertes',
            'Alertes FUNET',
            channelDescription:
                'Alertes FUNET. Le contenu privé n’est pas affiché.',
            importance: Importance.high,
            priority: Priority.high,
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction(
                'funet_alert_reply',
                'Répondre à OMNI',
                showsUserInterface: true,
              ),
            ],
          ),
        ),
        payload: shade.id,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
