import 'package:flutter/material.dart';
import 'package:funet/features/sounds/funet_sound.dart';
import 'package:funet/features/sounds/funet_sound_page.dart';

/// Zone son, distincte du lecteur et du profil.
class FunetSoundChip extends StatelessWidget {
  const FunetSoundChip({super.key, required this.sound});

  final FunetSound sound;

  @override
  Widget build(BuildContext context) {
    final creator = sound.creatorLabel?.trim();
    final label = creator == null || creator.isEmpty
        ? sound.title
        : '${sound.title} · $creator';
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('funet-sound-chip'),
          onTap: () => FunetSoundPage.open(context, sound),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.music_note_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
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
