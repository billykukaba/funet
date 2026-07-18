import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class TendanceWhyPage extends StatelessWidget {
  const TendanceWhyPage({super.key, required this.topic});

  final TendanceTopic topic;

  static void open(BuildContext context, TendanceTopic topic) {
    openFunetFullscreen(context, TendanceWhyPage(topic: topic));
  }

  @override
  Widget build(BuildContext context) {
    final reasons = topic.whyReasons.isEmpty
        ? const [
            'Populaire dans votre pays',
            'Forte progression récente',
          ]
        : topic.whyReasons;

    return FunetFullscreenScaffold(
      title: 'Pourquoi je vois ceci',
      subtitle: topic.title,
      body: ListView(
        padding: const EdgeInsets.all(FunetSpacing.l),
        children: [
          Text(
            'Cette tendance apparaît pour des raisons combinées — '
            'pas uniquement le nombre de vues.',
            style: TextStyle(
              height: 1.4,
              color: FunetColorRoles.secondaryText,
            ),
          ),
          const SizedBox(height: FunetSpacing.l),
          for (final r in reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '·',
                    style: TextStyle(
                      fontSize: 18,
                      color: FunetColorRoles.secondaryText,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r,
                      style: const TextStyle(fontSize: 15, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: FunetSpacing.l),
          Text(
            'Tu peux masquer le sujet ou demander moins de recommandations '
            'depuis le menu Plus.',
            style: TextStyle(
              fontSize: 13,
              color: FunetColorRoles.tertiaryText,
            ),
          ),
        ],
      ),
    );
  }
}
