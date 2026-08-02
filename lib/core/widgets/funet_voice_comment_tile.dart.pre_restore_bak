import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_voice_player.dart';

/// Affichage d’un commentaire vocal (transcription + lecteur premium).
///
/// L’audio fichier n’est pas encore connecté : lecture simulée de la durée.
class FunetVoiceCommentTile extends StatelessWidget {
  const FunetVoiceCommentTile({
    super.key,
    required this.author,
    required this.avatarUrl,
    required this.transcript,
    required this.duration,
    this.isMine = false,
    this.onLike,
    this.onReply,
    this.onMore,
  });

  final String author;
  final String avatarUrl;
  final String transcript;
  final Duration duration;
  final bool isMine;
  final VoidCallback? onLike;
  final VoidCallback? onReply;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: NetworkImage(avatarUrl),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  author,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isMine
                        ? FunetColorRoles.secondaryText
                        : Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                FunetVoicePlayer(
                  duration: duration,
                  darkText: false,
                  seed: author.hashCode ^ transcript.hashCode,
                  transcript: transcript,
                  showUnreadDot: !isMine,
                  initialListened: isMine,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    TextButton(
                      onPressed: onLike,
                      child: const Text('J’aime'),
                    ),
                    TextButton(
                      onPressed: onReply,
                      child: const Text('Répondre'),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Plus d’options',
                      onPressed: onMore,
                      icon: const FunetIcon(FunetSymbols.moreHoriz, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
