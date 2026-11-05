import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/features/home/presentation/alerts/funet_omni_alert_session_page.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_ingress.dart';

class FunetPhoneAlertDemoCard extends StatelessWidget {
  const FunetPhoneAlertDemoCard({super.key, this.speaker});

  @visibleForTesting
  final FunetOmniSpeaker? speaker;

  Future<void> _open(BuildContext context) async {
    final alert = FunetPhoneAlert.billyDemonstration();
    final delivery = await FunetPhoneAlertIngress.deliver(alert);
    if (!context.mounted) return;
    if (!delivery.posted && !delivery.duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le volet du système n’a pas affiché l’alerte.',
            key: Key('funet-phone-alert-not-posted'),
          ),
        ),
      );
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FunetOmniAlertSessionPage(
          alert: alert,
          speaker: speaker,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DecoratedBox(
        key: const Key('funet-phone-alert-demo'),
        decoration: BoxDecoration(
          color: FunetColorRoles.neutralSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alerte sur le téléphone',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: FunetColorRoles.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Démonstration. Le volet affiche seulement « Billy t’a envoyé '
                'un message ». OMNI attend ton accord avant de lire le texte, '
                'puis se désactive.',
                style: TextStyle(
                  color: FunetColorRoles.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('funet-phone-alert-demo-open'),
                onPressed: () => _open(context),
                child: const Text('Démonstration Billy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
