import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';

/// Résumé Jarvis mock — distingue faits / opinions / non vérifié.
Future<void> showTendanceJarvisSummary(
  BuildContext context,
  TendanceTopic topic,
) {
  final summary = TendanceMockData.jarvisSummaryFor(topic.id);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF121212),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Résumé Jarvis',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                const SizedBox(height: 6),
                Text(
                  'Généré automatiquement · ${topic.title}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: FunetColorRoles.secondaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.neutralSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: FunetColorRoles.neutralBorderSubtle,
                    ),
                  ),
                  child: Text(
                    'Contenu généré par Jarvis — vérifier les sources avant '
                    'de partager.',
                    style: TextStyle(
                      fontSize: 12,
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                ),
                const SizedBox(height: FunetSpacing.l),
                _section('Faits confirmés', summary.facts),
                _section('Opinions', summary.opinions),
                _section('Non vérifié', summary.unverified),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _section(String title, List<String> items) {
  return Padding(
    padding: const EdgeInsets.only(bottom: FunetSpacing.l),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '• $item',
              style: TextStyle(
                height: 1.35,
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ),
      ],
    ),
  );
}
