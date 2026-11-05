import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster.dart';

FunetPhoneAlertPoster createPhoneAlertPoster() => const _StubPhoneAlertPoster();

class _StubPhoneAlertPoster implements FunetPhoneAlertPoster {
  const _StubPhoneAlertPoster();

  @override
  Future<void> prepare({required void Function(String id) onOpened}) async {}

  @override
  Future<bool> post(FunetPhoneAlert shade) async => false;
}
