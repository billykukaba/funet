import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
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
                    FunetColors.cyan.withOpacity(0.12),
                    Colors.black.withOpacity(0.6),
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
                  Colors.black.withOpacity(0.35),
                  Colors.black.withOpacity(0.78),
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
                    _DiscovertPill(text: status),
                  ],
                ),
                const Spacer(),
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
                      color: Colors.white.withOpacity(0.78),
                      height: 1.3,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    FunetIcon(
                      FunetSymbols.schedule,
                      size: 16,
                      color: FunetColors.cyan.withOpacity(0.9),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        schedule,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: FunetColors.cyan.withOpacity(0.95),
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
    );
  }

  String _formatStatus(DateTime? time) {
    if (time == null) return 'PRÉVU';
    final diff = time.difference(DateTime.now());
    if (diff.isNegative) return 'EN COURS';
    if (diff.inMinutes <= 30) return 'BIENTÔT';
    return 'PRÉVU';
  }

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
    final day = days[local.weekday - 1];
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$day · $hh:$mm';
  }
}

class _DiscovertPill extends StatelessWidget {
  const _DiscovertPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: FunetColors.cyan.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color: FunetColors.cyan.withOpacity(0.95),
        ),
      ),
    );
  }
}
