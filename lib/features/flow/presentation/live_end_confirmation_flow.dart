import 'package:flutter/material.dart';
import 'package:funet/core/data/funet_published_content_store.dart';
import 'package:funet/core/models/home_short_clip.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/publication_badge_kind.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/video/funet_video_urls.dart';

/// Fin de LIVE : confirmation auteur (publier / supprimer) puis offre Short Lives.
abstract final class LiveEndConfirmationFlow {
  static Future<void> start(BuildContext context, LiveStream stream) async {
    final choice = await showModalBottomSheet<_LiveEndChoice>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => const _LiveEndConfirmSheet(),
    );

    if (!context.mounted || choice == null) return;

    if (choice == _LiveEndChoice.delete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Live supprimé — non publié.')),
      );
      Navigator.of(context).maybePop();
      return;
    }

    final publishedAt = DateTime.now();
    final post = Publication(
      id: 'past-live-${stream.id}-$publishedAt',
      authorName: stream.authorHandle.replaceFirst('@', ''),
      authorAvatar: stream.authorAvatar,
      type: PublicationType.longVideo,
      caption: stream.title,
      mediaUrl: FunetVideoUrls.resolve(stream.mediaUrl, seed: stream.id),
      likes: 0,
      comments: 0,
      shares: 0,
      views: stream.viewerCount,
      publishedAt: publishedAt,
      badgeKind: PublicationBadgeKind.livePast,
      liveHeldAt: stream.startedAt,
    );
    FunetPublishedContentStore.instance.publishPastLive(post);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Live publié dans Home (LIVE PASSÉ).')),
    );

    final wantShorts = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => const _JarvisShortLiveOfferSheet(),
    );

    if (!context.mounted) return;

    if (wantShorts == true) {
      final selected = await showModalBottomSheet<List<int>>(
        context: context,
        isScrollControlled: true,
        backgroundColor: FunetColorRoles.surfaceElevated,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        builder: (ctx) => _JarvisShortLivePickerSheet(stream: stream),
      );

      if (selected != null && selected.isNotEmpty) {
        final clips = selected.map((i) {
          return HomeShortClip(
            id: 'sl-${stream.id}-$i-$publishedAt',
            kind: HomeShortClipKind.shortLive,
            mediaUrl: FunetVideoUrls.samples[i % FunetVideoUrls.samples.length],
            author: stream.authorHandle,
            authorUsername: stream.authorHandle.replaceFirst('@', ''),
            caption: 'Moment ${i + 1} · ${stream.title}',
            likeLabel: '0',
            commentLabel: '0',
            publishedAt: DateTime.now(),
          );
        }).toList();
        FunetPublishedContentStore.instance.addShortLives(clips);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${clips.length} Short Live(s) publiés après validation.',
              ),
            ),
          );
        }
      }
    }

    if (context.mounted) Navigator.of(context).maybePop();
  }
}

enum _LiveEndChoice { publish, delete }

class _LiveEndConfirmSheet extends StatelessWidget {
  const _LiveEndConfirmSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Votre live est terminé',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'FUNET / JARVIS ne publie rien sans votre accord. '
              'Souhaitez-vous publier le replay ou supprimer le live ?',
              style: TextStyle(color: Colors.white.withOpacity(0.72), height: 1.35),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, _LiveEndChoice.publish),
              child: const Text('Publier le live'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, _LiveEndChoice.delete),
              child: const Text('Supprimer le live'),
            ),
          ],
        ),
      ),
    );
  }
}

class _JarvisShortLiveOfferSheet extends StatelessWidget {
  const _JarvisShortLiveOfferSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'JARVIS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: FunetColorRoles.activeIndicator.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Voulez-vous créer des Short Lives à partir des meilleurs '
              'moments de votre direct ?',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rien ne sera publié sans votre validation.',
              style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui, proposer des moments'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non merci'),
            ),
          ],
        ),
      ),
    );
  }
}

class _JarvisShortLivePickerSheet extends StatefulWidget {
  const _JarvisShortLivePickerSheet({required this.stream});

  final LiveStream stream;

  @override
  State<_JarvisShortLivePickerSheet> createState() =>
      _JarvisShortLivePickerSheetState();
}

class _JarvisShortLivePickerSheetState
    extends State<_JarvisShortLivePickerSheet> {
  final _selected = <int>{0, 2};

  static const _moments = [
    'Ouverture — énergie',
    'Échange avec le public',
    'Moment fort · drop',
    'Clôture',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Moments proposés par JARVIS',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sélectionnez les extraits à transformer en Short Lives.',
              style: TextStyle(color: Colors.white.withOpacity(0.65)),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _moments.length; i++)
              CheckboxListTile(
                value: _selected.contains(i),
                onChanged: (v) {
                  setState(() {
                    if (v == true) {
                      _selected.add(i);
                    } else {
                      _selected.remove(i);
                    }
                  });
                },
                title: Text(_moments[i]),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.pop(context, _selected.toList()..sort()),
              child: const Text('Publier les Short Lives sélectionnés'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
          ],
        ),
      ),
    );
  }
}
