import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/tendance/tendance_nav.dart';

/// Regroupement multilingue mock.
class TendanceLanguageGroups extends StatelessWidget {
  const TendanceLanguageGroups({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            FunetSpacing.l,
            FunetSpacing.xl,
            FunetSpacing.l,
            FunetSpacing.m,
          ),
          child: Text(
            'Par langue',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        SizedBox(
          height: 108,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: FunetSpacing.l),
            itemCount: TendanceMockData.languageGroups.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final g = TendanceMockData.languageGroups[i];
              return FunetPressable(
                onTap: () {
                  final first = TendanceMockData.topicById(g.topicIds.first);
                  if (first != null) TendanceNav.openDetail(context, first);
                },
                scale: 0.97,
                child: Container(
                  width: 148,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: FunetColorRoles.neutralSurface,
                    borderRadius: BorderRadius.circular(FunetRadius.s),
                    border: Border.all(
                      color: FunetColorRoles.neutralBorderSubtle,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FunetIcon(
                            FunetSymbols.language,
                            size: 18,
                            color: FunetColorRoles.neutralIcon,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            g.code,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        g.label,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        g.countLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: FunetColorRoles.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
