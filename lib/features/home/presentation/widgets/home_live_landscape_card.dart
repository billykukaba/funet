import 'package:flutter/material.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/publications/widgets/publication_type_label.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_live_pulse_dot.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';

/// Lives recommandés redesignés — paysage large (distinct des Short Lives).
abstract final class HomeLiveLandscapeDims {
  static double railHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.desktop) return 168;
    if (w >= FunetBreakpoints.tablet) return 158;
    return 148;
  }

  static double cardWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 300;
    if (w >= FunetBreakpoints.desktop) return 280;
    if (w >= FunetBreakpoints.tablet) return 268;
    return 252;
  }
}

class HomeLiveLandscapeCard extends StatelessWidget {
  const HomeLiveLandscapeCard({super.key, required this.stream});

  final LiveStream stream;

  static String _formatViewers(int count) {
    if (count >= 1000) {
      final k = count / 1000;
      return k >= 10 ? '${k.round()} k' : '${k.toStringAsFixed(1)} k';
    }
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    final width = HomeLiveLandscapeDims.cardWidth(context);
    final radius = BorderRadius.circular(FunetRadius.l);
    final pub = FunetPublicationContext.fromLiveStream(stream);

    return FunetPressable(
      onTap: () => LiveViewPage.open(context, stream),
      scale: FunetMotion.pressScale,
      borderRadius: radius,
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: FunetShadows.card,
            color: const Color(0xFF12151C),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(10, 8, 10, 0),
                  child: PublicationTypeLabel(
                    kind: FunetPublicationKind.live,
                    padding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      SizedBox(
                        width: width * 0.48,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              stream.mediaUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const ColoredBox(
                                color: Color(0xFF1A1F28),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: FunetColorRoles.liveState,
                                  borderRadius:
                                      BorderRadius.circular(FunetRadius.xs),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FunetLivePulseDot(
                                      size: 5,
                                      color: Colors.white,
                                      showHalo: false,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'LIVE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stream.authorHandle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FunetTypography.labelSmall(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                stream.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: FunetTypography.labelMedium().copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  const FunetIcon(
                                    FunetSymbols.visibility,
                                    size: 14,
                                    color: FunetColorRoles.iconSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatViewers(stream.viewerCount),
                                    style: FunetTypography.labelSmall(),
                                  ),
                                  const Spacer(),
                                  JarvisPublicationButton(
                                    publication: pub,
                                    size: 22,
                                  ),
                                ],
                              ),
                            ],
                          ),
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
