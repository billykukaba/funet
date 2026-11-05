import 'package:flutter/material.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_announcement_geometry.dart';

/// Carte Annonce Home — 3 × 3,5 m, coins arrondis.
class FunetHomeAnnouncementCard extends StatelessWidget {
  const FunetHomeAnnouncementCard({
    super.key,
    required this.announcement,
    this.onTap,
    this.scale,
  });

  final Publication announcement;
  final VoidCallback? onTap;
  final double? scale;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final s = scale ??
            FunetHomeAnnouncementGeometry.scaleFor(
              constraints.maxWidth > 0
                  ? constraints.maxWidth
                  : MediaQuery.sizeOf(context).width,
            );

        final width = FunetHomeAnnouncementGeometry.itemWidth * s;
        final height = FunetHomeAnnouncementGeometry.itemHeight * s;
        final radius = FunetHomeAnnouncementGeometry.cornerRadius * s;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: _AnnouncementFace(
                announcement: announcement,
                scale: s,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Rangée horizontale Home — scroll sans bloquer le vertical.
///
/// Géométrie 3 + 0,1 : la 3ᵉ carte reste partiellement visible.
class FunetHomeAnnouncementRow extends StatelessWidget {
  const FunetHomeAnnouncementRow({
    super.key,
    this.announcements,
    this.onAnnouncementTap,
  });

  final List<Publication>? announcements;
  final ValueChanged<int>? onAnnouncementTap;

  @override
  Widget build(BuildContext context) {
    final items = (announcements ?? MockData.homeAnnouncements())
        .where((p) => p.isDiscovert)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = FunetHomeAnnouncementGeometry.scaleFor(
          constraints.maxWidth,
        );
        final spacing =
            FunetHomeAnnouncementGeometry.itemSpacing * scale;
        final height =
            FunetHomeAnnouncementGeometry.itemHeight * scale;

        return SizedBox(
          height: height,
          child: NotificationListener<ScrollNotification>(
            onNotification: (_) => false,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              primary: false,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: items.length,
              separatorBuilder: (_, __) => SizedBox(width: spacing),
              itemBuilder: (context, index) {
                return FunetHomeAnnouncementCard(
                  announcement: items[index],
                  scale: scale,
                  onTap: () => onAnnouncementTap?.call(index),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _AnnouncementFace extends StatelessWidget {
  const _AnnouncementFace({
    required this.announcement,
    required this.scale,
  });

  final Publication announcement;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final title =
        announcement.discovertTitle?.trim().isNotEmpty == true
            ? announcement.discovertTitle!
            : announcement.caption;
    final when = _formatHorizon(announcement.eventTime);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (announcement.mediaUrl.isNotEmpty)
          Image.network(
            announcement.mediaUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF0A1120),
            ),
          )
        else
          const ColoredBox(color: Color(0xFF0A1120)),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.78),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(0.22 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 0.14 * scale,
                  vertical: 0.07 * scale,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.48),
                  borderRadius: BorderRadius.circular(0.12 * scale),
                ),
                child: Text(
                  'ANNONCE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 0.18 * scale,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.02 * scale,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 0.32 * scale,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              if (when != null) ...[
                SizedBox(height: 0.1 * scale),
                Text(
                  when,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: FunetColorRoles.secondaryText,
                    fontSize: 0.22 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Horizon lisible — aucune limite artificielle (jours → > 3 ans).
  static String? _formatHorizon(DateTime? time) {
    if (time == null) return null;
    final diff = time.difference(DateTime.now());
    if (diff.isNegative) return 'En cours';

    final days = diff.inDays;
    if (days < 1) {
      final hours = diff.inHours;
      if (hours <= 0) return 'Bientôt';
      return hours == 1 ? 'Dans 1 heure' : 'Dans $hours heures';
    }
    if (days < 14) {
      return days == 1 ? 'Dans 1 jour' : 'Dans $days jours';
    }
    if (days < 60) {
      final weeks = (days / 7).round().clamp(2, 8);
      return 'Dans $weeks semaines';
    }
    if (days < 365) {
      final months = (days / 30).round().clamp(2, 11);
      return months == 1 ? 'Dans 1 mois' : 'Dans $months mois';
    }
    final years = (days / 365).floor();
    if (years >= 3) {
      return 'Dans plus de 3 ans';
    }
    return years <= 1 ? 'Dans 1 an' : 'Dans $years ans';
  }
}
