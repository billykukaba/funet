import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/sounds/funet_sound.dart';
import 'package:funet/features/sounds/funet_sound_catalog.dart';
import 'package:funet/features/sounds/funet_sound_page.dart';
import 'package:funet/features/sounds/funet_sound_preview.dart';

class FunetSoundPage extends StatefulWidget {
  const FunetSoundPage({super.key, required this.sound});

  final FunetSound sound;

  static void open(BuildContext context, FunetSound sound) {
    openFunetFullscreen(context, FunetSoundPage(sound: sound));
  }

  @override
  State<FunetSoundPage> createState() => _FunetSoundPageState();
}

class _FunetSoundPageState extends State<FunetSoundPage> {
  final String _ownerId = 'sound-page-${DateTime.now().microsecondsSinceEpoch}';
  var _playing = false;
  var _paused = false;
  String? _error;

  FunetSound get sound => widget.sound;

  @override
  void dispose() {
    FunetSoundPreviewHub.release(_ownerId);
    super.dispose();
  }

  Future<void> _togglePreview() async {
    if (!sound.canPreview) return;
    final source = sound.audioSource!.trim();
    try {
      if (_playing) {
        await FunetSoundPreviewHub.pause(_ownerId);
        if (!mounted) return;
        setState(() {
          _playing = false;
          _paused = true;
          _error = null;
        });
        return;
      }
      if (_paused) {
        await FunetSoundPreviewHub.resume(_ownerId);
        if (!mounted) return;
        setState(() {
          _playing = true;
          _paused = false;
          _error = null;
        });
        return;
      }
      await FunetSoundPreviewHub.play(_ownerId, source);
      FunetSoundPreviewHub.listenComplete(_ownerId, () {
        if (!mounted) return;
        setState(() {
          _playing = false;
          _paused = false;
        });
      });
      if (!mounted) return;
      setState(() {
        _playing = true;
        _paused = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _paused = false;
        _error = 'Lecture impossible. La source audio n’a pas pu être lue.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (sound.availability != FunetSoundAvailability.available) {
      return _scaffold(
        context,
        body: const _Message(
          title: 'Son indisponible',
          body:
              'Ce son a été retiré ou n’est plus accessible. Aucune création n’est lancée.',
        ),
      );
    }

    final videos = FunetSoundCatalog.videosFor(sound.id);
    final creator = sound.creatorLabel?.trim();

    return _scaffold(
      context,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            sound.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (creator != null && creator.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(creator, style: const TextStyle(color: Colors.white70)),
          ],
          const SizedBox(height: 8),
          Text(
            sound.originLabel,
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          if (sound.isDemonstration) ...[
            const SizedBox(height: 4),
            const Text(
              'Données de démonstration',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            '${videos.length} vidéo${videos.length > 1 ? 's' : ''}',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (!sound.canPreview)
            const _Message(
              title: 'Préécoute indisponible',
              body:
                  'Aucun fichier audio n’est associé à ce son. La lecture n’est pas simulée.',
            )
          else ...[
            FilledButton(
              key: const ValueKey('funet-sound-preview'),
              onPressed: _togglePreview,
              child: Text(
                _playing
                    ? 'Pause'
                    : _paused
                        ? 'Reprendre'
                        : 'Écouter',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.white70)),
            ],
          ],
          const SizedBox(height: 12),
          if (sound.canReuse)
            FilledButton(
              key: const ValueKey('funet-use-sound'),
              onPressed: () {
                PublishCreatePage.open(
                  context,
                  PublishType.shortVideo,
                  sound: sound,
                );
              },
              child: const Text('Utiliser ce son'),
            )
          else
            const _Message(
              title: 'Réutilisation non autorisée',
              body:
                  'Les droits de ce son ne sont pas établis. Il n’est pas proposé pour une nouvelle vidéo.',
            ),
          const SizedBox(height: 20),
          const Text(
            'Vidéos avec ce son',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (videos.isEmpty)
            const _Message(
              title: 'Aucune vidéo',
              body: 'Aucune vidéo accessible n’utilise ce son.',
            )
          else
            for (final video in videos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  video.author,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  video.demonstration
                      ? '${video.caption}\nDémonstration'
                      : video.caption,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
        ],
      ),
    );
  }

  Widget _scaffold(BuildContext context, {required Widget body}) {
    return Scaffold(
      backgroundColor: const Color(0xFF02070D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF02070D),
        foregroundColor: Colors.white,
        title: const Text('Son'),
      ),
      body: body,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: Colors.white70, height: 1.3)),
        ],
      ),
    );
  }
}
