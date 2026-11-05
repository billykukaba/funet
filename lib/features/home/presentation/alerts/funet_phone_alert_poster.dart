import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';

/// Affiche une alerte dans le volet du système. Le contenu privé est refusé.
abstract class FunetPhoneAlertPoster {
  Future<void> prepare({required void Function(String id) onOpened});

  Future<bool> post(FunetPhoneAlert shade);
}

class FunetPhoneAlertDelivery {
  const FunetPhoneAlertDelivery({
    required this.posted,
    required this.duplicate,
  });

  final bool posted;
  final bool duplicate;
}
