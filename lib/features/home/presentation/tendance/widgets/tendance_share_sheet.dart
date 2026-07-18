import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_sparkline.dart';

Future<void> showTendanceShareSheet(
  BuildContext context,
  TendanceTopic topic,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF121212),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Partager la tendance',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(FunetSpacing.m),
                decoration: BoxDecoration(
                  color: FunetColorRoles.neutralSurface,
                  borderRadius: FunetRadius.cardBorder,
                  border:
                      Border.all(color: FunetColorRoles.neutralBorderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '#${topic.rank}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        Text(
                          'FUNET',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.2,
                            color: FunetColorRoles.tertiaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topic.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${topic.publicationsLabel} · ${TendanceMockData.momentumLabel(topic.momentum)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: FunetColorRoles.secondaryText,
                      ),
                    ),
                    if (topic.sparkline.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      TendanceSparkline(values: topic.sparkline, width: 120),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FunetButton(
                label: 'Partager le sujet',
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Partage du sujet (mock)'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                variant: FunetButtonVariant.outline,
              ),
              const SizedBox(height: 8),
              FunetButton(
                label: 'Partager une synthèse',
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Synthèse partagée (mock)'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                variant: FunetButtonVariant.secondary,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: FunetIcon(
                  FunetSymbols.link,
                  color: FunetColorRoles.neutralIcon,
                ),
                title: const Text('Copier le lien de la carte'),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Lien de carte copié'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
