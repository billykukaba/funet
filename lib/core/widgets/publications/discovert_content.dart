import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Discovert — annonce Live (sujet, jour, heure, état).
class DiscovertContent extends StatelessWidget {
  const DiscovertContent({
    super.key,
    required this.title,
    required this.caption,
    required this.mediaUrl,
    required this.eventTime,
  });

  final String title;
  final String caption;
  final String mediaUrl;
  final DateTime? eventTime;

  @override
  Widget build(BuildContext context) {
    final schedule = _formatSchedule(eventTime);
    final status = _formatStatus(eventTime);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (mediaUrl.isNotEmpty)
            Image.network(mediaUrl, fit: BoxFit.cover)
          else
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    FunetColorRoles.neutralSurfaceStrong,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.78),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _DiscovertPill(text: 'DISCOVERT'),
                    const SizedBox(width: 8),
                    _DiscovertPill(text: status, live: status == 'EN COURS'),
                  ],
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      if (caption.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.78),
                            height: 1.3,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const FunetIcon(
                            FunetSymbols.schedule,
                            size: 16,
                            color: FunetColorRoles.neutralIcon,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              schedule,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: FunetColorRoles.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatStatus(DateTime? time) {
    if (time == null) return 'PRÉVU';
    final diff = time.difference(DateTime.now());
    if (diff.isNegative) return 'EN COURS';
    if (diff.inMinutes <= 30) return 'BIENTÔT';
    return 'PRÉVU';
  }

  /// Affiche une date lisible selon la distance (heures / jours / semaines / mois).
  String _formatSchedule(DateTime? time) {
    if (time == null) return 'Jour et heure à confirmer';
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];
    final local = time.toLocal();
    final now = DateTime.now();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final clock = '$hh:$mm';
    final dayDelta = DateTime(local.year, local.month, local.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;

    // Plusieurs mois → date complète.
    if (dayDelta >= 60) {
      final d = local.day.toString().padLeft(2, '0');
      final m = local.month.toString().padLeft(2, '0');
      return '$d/$m/${local.year} · $clock';
    }
    // Plusieurs semaines → jour/mois + heure.
    if (dayDelta >= 14) {
      final d = local.day.toString().padLeft(2, '0');
      final m = local.month.toString().padLeft(2, '0');
      return '$d/$m · $clock';
    }
    // Proche (aujourd’hui → ~2 semaines) → jour de semaine + heure.
    return '${days[local.weekday - 1]} · $clock';
  }
}

class _DiscovertPill extends StatelessWidget {
  const _DiscovertPill({required this.text, this.live = false});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: live
            ? FunetColorRoles.liveState.withValues(alpha: 0.16)
            : FunetColorRoles.neutralSurfaceStrong,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color:
              live ? FunetColorRoles.liveState : FunetColorRoles.secondaryText,
        ),
      ),
    );
  }
}
