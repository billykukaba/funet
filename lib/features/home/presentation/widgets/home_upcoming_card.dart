import 'package:flutter/material.dart';
import 'package:funet/core/data/upcoming_mock_data.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Dimensions « À venir » — rail Tendance-like, cartes un peu plus grandes.
abstract final class HomeUpcomingDims {
  static double railHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 268;
    if (w >= FunetBreakpoints.desktop) return 252;
    if (w >= FunetBreakpoints.tablet) return 240;
    return 232;
  }

  static double cardWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    // Tendance creators = 160 → légèrement plus large.
    if (w >= FunetBreakpoints.wide) return 196;
    if (w >= FunetBreakpoints.desktop) return 188;
    if (w >= FunetBreakpoints.tablet) return 180;
    return 172;
  }
}

class HomeUpcomingCard extends StatelessWidget {
  const HomeUpcomingCard({super.key, required this.teaser});

  final UpcomingTeaser teaser;

  @override
  Widget build(BuildContext context) {
    final width = HomeUpcomingDims.cardWidth(context);
    final radius = BorderRadius.circular(FunetRadius.l);

    return FunetPressable(
      scale: FunetMotion.pressScale,
      borderRadius: radius,
      onTap: () {},
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: FunetShadows.floating,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(teaser.mediaUrl, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x55000000),
                        Color(0x14000000),
                        Color(0xB8000000),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(FunetRadius.xs),
                      border: Border.all(
                        color: FunetColorRoles.jarvisListening.withOpacity(0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FunetIcon(
                          FunetSymbols.schedule,
                          size: 12,
                          color: FunetColorRoles.jarvisListening,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          teaser.whenLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        teaser.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FunetTypography.labelSmall(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        teaser.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
