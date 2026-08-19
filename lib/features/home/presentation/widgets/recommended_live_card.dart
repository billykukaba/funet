import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';
import 'package:funet/core/publications/widgets/jarvis_publication_button.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_live_pulse_dot.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';
import 'package:funet/features/home/presentation/widgets/recommended_live_dims.dart';

export 'package:funet/features/home/presentation/widgets/recommended_live_dims.dart';

/// Carte Live recommandé Home — **jamais d’autoplay** (preview image uniquement).
///
/// Tap → ouverture du Live (session existante). Hover desktop via [FunetPressable].
class RecommendedLiveCard extends StatelessWidget {
  const RecommendedLiveCard({super.key, required this.stream});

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
    final width = RecommendedLiveDims.cardWidth(context);
    final radius = BorderRadius.circular(FunetRadius.l);
    final pub = FunetPublicationContext.fromLiveStream(stream);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = (width * dpr).round().clamp(320, 900);
    final reason = LiveMockData.homeRecommendReason(stream);
    final viewers = _formatViewers(stream.viewerCount);

    return Semantics(
      button: true,
      label:
          'Live maintenant, ${stream.authorHandle}, ${stream.title}, $viewers spectateurs',
      child: FunetPressable(
        onTap: () => LiveViewPage.open(context, stream),
        scale: 0.985,
        borderRadius: radius,
        child: SizedBox(
          width: width,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
              boxShadow: [
                ...FunetShadows.floating,
                BoxShadow(
                  color: FunetColorRoles.liveState.withOpacity(0.18),
                  blurRadius: 24,
                  spreadRadius: -6,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Miniature figée — aucun flux Live chargé dans Home.
                  Image.network(
                    stream.mediaUrl,
                    fit: BoxFit.cover,
                    cacheWidth: cacheW,
                    filterQuality: FilterQuality.medium,
                    frameBuilder: (context, child, frame, wasSync) {
                      if (wasSync || frame != null) return child;
                      return const ColoredBox(
                        color: Color(0xFF141820),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white24,
                            ),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFF141820),
                      child: Center(
                        child: FunetIcon(
                          FunetSymbols.videocam,
                          color: Colors.white38,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x70000000),
                          Color(0x10000000),
                          Color(0x00000000),
                          Color(0xE6000000),
                        ],
                        stops: [0, 0.22, 0.48, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _LiveNowBadge(),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.48),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.10),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const FunetIcon(
                            FunetSymbols.visibility,
                            size: 13,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            viewers,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 12,
                    bottom: 14,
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
                              borderColor: Colors.white.withOpacity(0.9),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stream.authorHandle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: FunetTypography.labelMedium(
                                      color: Colors.white,
                                    ).copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  if (stream.topic.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      stream.topic,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.55),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            JarvisPublicationButton(
                              publication: pub,
                              size: 22,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          stream.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            height: 1.22,
                            letterSpacing: -0.1,
                          ),
                        ),
                        if (reason != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            reason,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.62),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.1,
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
      ),
    );
  }
}

/// Badge LIVE FUNET — pulse discret, pas un simple pill générique.
class _LiveNowBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
      decoration: BoxDecoration(
        color: FunetColorRoles.liveState,
        borderRadius: BorderRadius.circular(FunetRadius.xs),
        boxShadow: [
          BoxShadow(
            color: FunetColorRoles.liveState.withOpacity(0.45),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FunetLivePulseDot(
            size: 6,
            color: Colors.white,
            showHalo: true,
          ),
          SizedBox(width: 6),
          Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.85,
            ),
          ),
        ],
      ),
    );
  }
}
