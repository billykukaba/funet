import 'package:flutter/material.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_live_pulse_dot.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';

/// Dimensions responsive des cartes « Lives recommandés » (signature Home FUNET).
abstract final class HomeLiveRecoDims {
  static double railHeight(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 380;
    if (w >= FunetBreakpoints.desktop) return 350;
    if (w >= FunetBreakpoints.tablet) return 320;
    return 292;
  }

  static double cardWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= FunetBreakpoints.wide) return 248;
    if (w >= FunetBreakpoints.desktop) return 232;
    if (w >= FunetBreakpoints.tablet) return 216;
    return 198;
  }

  static double radius(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= FunetBreakpoints.tablet ? 22.0 : 20.0;
  }
}

/// Carte Live immersive — signature visuelle Home FUNET.
class HomeLiveRecoCard extends StatelessWidget {
  const HomeLiveRecoCard({
    super.key,
    required this.stream,
  });

  final LiveStream stream;

  static String _formatViewers(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)} M';
    }
    if (count >= 1000) {
      final k = count / 1000;
      return k >= 10 ? '${k.round()} k' : '${k.toStringAsFixed(1)} k';
    }
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    final width = HomeLiveRecoDims.cardWidth(context);
    final radius = HomeLiveRecoDims.radius(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (width * dpr).round().clamp(280, 720);
    final borderRadius = BorderRadius.circular(radius);

    return FunetPressable(
      onTap: () => LiveViewPage.open(context, stream),
      scale: FunetMotion.pressScale,
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            boxShadow: [
              ...FunetShadows.floating,
              BoxShadow(
                color: FunetColorRoles.liveState.withOpacity(0.14),
                blurRadius: 18,
                spreadRadius: -4,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  stream.mediaUrl,
                  fit: BoxFit.cover,
                  cacheWidth: cacheW,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFF1A1F28),
                    child: Center(
                      child: FunetIcon(
                        FunetSymbols.videocam,
                        color: FunetColorRoles.neutralIcon,
                      ),
                    ),
                  ),
                ),
                // Profondeur haut + bas.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66000000),
                        Color(0x14000000),
                        Color(0x00000000),
                        Color(0xA6000000),
                      ],
                      stops: [0, 0.22, 0.48, 1],
                    ),
                  ),
                ),
                const Positioned(
                  top: 12,
                  left: 12,
                  child: _LiveBadge(),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _ViewersChip(label: _formatViewers(stream.viewerCount)),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          FunetAvatar(
                            imageUrl: stream.authorAvatar,
                            size: 34,
                            borderWidth: 1.5,
                            borderColor: Colors.white.withOpacity(0.85),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stream.authorHandle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FunetTypography.labelMedium(
                                color: Colors.white,
                              ).copyWith(
                                fontWeight: FontWeight.w700,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x99000000),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stream.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: 0.1,
                          shadows: [
                            Shadow(
                              color: Color(0xB3000000),
                              blurRadius: 8,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      if (stream.topic.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          stream.topic,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.72),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFF2D55),
            Color(0xFFE11D48),
          ],
        ),
        borderRadius: BorderRadius.circular(FunetRadius.xs),
        boxShadow: [
          BoxShadow(
            color: FunetColorRoles.liveState.withOpacity(0.55),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetLivePulseDot(size: 6, color: Colors.white, showHalo: false),
          SizedBox(width: 5),
          Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewersChip extends StatelessWidget {
  const _ViewersChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.48),
        borderRadius: BorderRadius.circular(FunetRadius.xs),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetIcon(
            FunetSymbols.visibility,
            size: 13,
            color: Colors.white.withOpacity(0.92),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
