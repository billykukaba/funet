import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Discovert — upcoming live / event announcement body.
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
    final countdown = _formatCountdown(eventTime);

    return Expanded(
      child: ClipRRect(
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
                    Colors.black.withOpacity(0.72),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _DiscovertPill(text: 'DISCOVERT · COMING SOON'),
                  const Spacer(),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: FunetColors.cyan.withOpacity(0.9),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        countdown,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: FunetColors.cyan.withOpacity(0.95),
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
    );
  }

  String _formatCountdown(DateTime? time) {
    if (time == null) return 'Schedule TBA';
    final diff = time.difference(DateTime.now());
    if (diff.isNegative) return 'Starting now';
    if (diff.inDays > 0) return 'In ${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) {
      return 'In ${diff.inHours}h ${diff.inMinutes % 60}m';
    }
    return 'In ${diff.inMinutes}m';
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
          letterSpacing: 1.1,
          color: FunetColors.cyan.withOpacity(0.95),
        ),
      ),
    );
  }
}
