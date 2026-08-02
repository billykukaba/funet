import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_typing_dots.dart';

enum JarvisGenerationPhase {
  thinking,
  writing,
  responding,
  done,
  error,
  stopped
}

/// ✦ Jarvis réfléchit / écrit / répond…
class JarvisThinkingIndicator extends StatelessWidget {
  const JarvisThinkingIndicator({
    super.key,
    required this.phase,
  });

  final JarvisGenerationPhase phase;

  String get label => switch (phase) {
        JarvisGenerationPhase.thinking => 'Jarvis réfléchit…',
        JarvisGenerationPhase.writing => 'Jarvis écrit…',
        JarvisGenerationPhase.responding => 'Jarvis répond…',
        JarvisGenerationPhase.done => '',
        JarvisGenerationPhase.error => 'Jarvis est momentanément indisponible.',
        JarvisGenerationPhase.stopped => 'Réponse arrêtée.',
      };

  int get _activeDots => switch (phase) {
        JarvisGenerationPhase.thinking => 1,
        JarvisGenerationPhase.writing => 2,
        JarvisGenerationPhase.responding => 3,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    if (phase == JarvisGenerationPhase.done) {
      return const SizedBox.shrink();
    }

    final reduce = FunetMotion.reduce(context);

    return Semantics(
      liveRegion: true,
      label: label,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '✦',
              style: TextStyle(
                color: FunetColorRoles.activeIndicator,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  color: FunetColorRoles.secondaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (_activeDots > 0) ...[
              const SizedBox(width: 10),
              if (reduce)
                Text(
                  '●' * _activeDots,
                  style: TextStyle(
                    color: FunetColorRoles.tertiaryText,
                    fontSize: 10,
                  ),
                )
              else
                const FunetTypingDots(size: 5),
            ],
          ],
        ),
      ),
    );
  }
}
