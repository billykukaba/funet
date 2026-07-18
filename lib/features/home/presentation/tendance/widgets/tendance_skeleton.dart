import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_empty_state.dart';

/// Skeleton pulse Tendance (150).
class FunetTendanceSkeleton extends StatefulWidget {
  const FunetTendanceSkeleton({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<FunetTendanceSkeleton> createState() => _FunetTendanceSkeletonState();
}

class _FunetTendanceSkeletonState extends State<FunetTendanceSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final opacity = 0.35 + _pulse.value * 0.35;
        return Opacity(
          opacity: opacity,
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(FunetSpacing.l),
            children: [
              _bone(height: 160, radius: FunetRadius.image),
              const SizedBox(height: 16),
              for (var i = 0; i < widget.itemCount; i++) ...[
                Row(
                  children: [
                    _bone(width: 36, height: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bone(height: 14, width: double.infinity),
                          const SizedBox(height: 8),
                          _bone(height: 12, width: 140),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _bone({double? width, required double height, double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Panneaux empty / offline / erreur / expiré.
abstract final class TendanceStatusPanel {
  static Widget offline({VoidCallback? onAction}) => FunetEmptyState(
        title: 'Hors ligne',
        message: 'Connecte-toi pour charger les tendances.',
        icon: FunetSymbols.publicGlobe,
        actionLabel: 'Réessayer',
        onAction: onAction,
      );

  static Widget error({VoidCallback? onAction}) => FunetEmptyState(
        title: 'Impossible de charger',
        message: 'Une erreur est survenue. Réessaie dans un instant.',
        icon: FunetSymbols.autorenew,
        actionLabel: 'Réessayer',
        onAction: onAction,
      );

  static Widget expired({VoidCallback? onAction}) => FunetEmptyState(
        title: 'Tendance expirée',
        message: 'Cette tendance n’est plus active.',
        icon: FunetSymbols.schedule,
        actionLabel: 'Retour',
        onAction: onAction,
      );
}

/// Alias utilisé par [TendanceStatusView].
typedef TendanceSkeleton = FunetTendanceSkeleton;

/// Empty state pour filtre détail sans résultats.
class TendanceEmptyFilter extends StatelessWidget {
  const TendanceEmptyFilter({super.key, this.onReset});

  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FunetSpacing.xl),
      child: FunetEmptyState(
        title: 'Aucun contenu',
        message: 'Aucune publication pour ce filtre.',
        icon: FunetSymbols.dynamicFeed,
        compact: true,
        actionLabel: onReset != null ? 'Tout afficher' : null,
        onAction: onReset,
      ),
    );
  }
}
