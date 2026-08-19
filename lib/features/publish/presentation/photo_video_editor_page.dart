import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/video/flow_deep_link_store.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_pressable.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';
import 'package:funet/features/publish/photo_video/funet_photo_video_player.dart';
import 'package:funet/features/publish/photo_video/photo_video_catalog.dart';
import 'package:funet/features/publish/photo_video/photo_video_models.dart';
import 'package:funet/features/publish/photo_video/photo_video_store.dart';

/// Éditeur premium Photo → Vidéo FUNET.
class PhotoVideoEditorPage extends StatefulWidget {
  const PhotoVideoEditorPage({super.key});

  static void open(BuildContext context) {
    openFunetFullscreen(context, const PhotoVideoEditorPage());
  }

  @override
  State<PhotoVideoEditorPage> createState() => _PhotoVideoEditorPageState();
}

class _PhotoVideoEditorPageState extends State<PhotoVideoEditorPage> {
  late PhotoVideoProject _project;
  final _captionCtrl = TextEditingController();
  var _tab = _EditorTab.photos;
  var _publishing = false;
  final _playerKey = GlobalKey<FunetPhotoVideoPlayerState>();

  @override
  void initState() {
    super.initState();
    _project = PhotoVideoProject(
      id: 'pv-${DateTime.now().millisecondsSinceEpoch}',
      slides: [],
    );
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final added = <PhotoVideoSlide>[];
      for (final f in result.files) {
        final bytes = f.bytes;
        if (bytes == null || bytes.isEmpty) {
          // Fallback Web / path-only : seed réseau.
          added.add(
            PhotoVideoSlide(
              id: 's-${DateTime.now().microsecondsSinceEpoch}-${f.name}',
              networkUrl:
                  'https://picsum.photos/seed/${f.name.hashCode}/1080/1920',
            ),
          );
          continue;
        }
        if (bytes.lengthInBytes > 12 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Photo trop lourde · ${f.name}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          continue;
        }
        added.add(
          PhotoVideoSlide(
            id: 's-${DateTime.now().microsecondsSinceEpoch}-${f.name}',
            bytes: Uint8List.fromList(bytes),
            networkUrl:
                'https://picsum.photos/seed/${f.name.hashCode.abs()}/1080/1920',
          ),
        );
      }
      if (added.isEmpty) return;
      setState(() => _project.slides.addAll(added));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de charger les photos'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _removeAt(int i) {
    setState(() => _project.slides.removeAt(i));
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _project.slides.removeAt(oldIndex);
      _project.slides.insert(newIndex, item);
    });
  }

  Future<void> _openMusic() async {
    final track = await showFunetSheet<PhotoVideoTrack>(
      context,
      child: const _MusicLibrarySheet(),
    );
    if (track == null || !mounted) return;
    setState(() {
      _project.track = track;
      PhotoVideoMusicCatalog.syncSlidesToTrack(_project.slides, track);
    });
  }

  Future<void> _pickDeviceAudio() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['mp3', 'm4a', 'wav', 'aac', 'ogg'],
        withData: false,
      );
      if (result == null || result.files.isEmpty) return;
      final f = result.files.first;
      final name = f.name.toLowerCase();
      final ok = name.endsWith('.mp3') ||
          name.endsWith('.m4a') ||
          name.endsWith('.wav') ||
          name.endsWith('.aac') ||
          name.endsWith('.ogg');
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Format audio non compatible'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _project.track = PhotoVideoTrack(
          id: 'device-${f.name.hashCode}',
          title: f.name,
          artist: 'Mon appareil',
          duration: const Duration(seconds: 12),
          source: PhotoVideoAudioSource.device,
        );
        if (_project.slides.isNotEmpty) {
          PhotoVideoMusicCatalog.syncSlidesToTrack(
            _project.slides,
            _project.track!,
          );
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’importer ce fichier audio'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _recordMock() async {
    setState(() {
      _project.track = const PhotoVideoTrack(
        id: 'rec-local',
        title: 'Enregistrement vocal',
        artist: 'Vous',
        duration: Duration(seconds: 8),
        source: PhotoVideoAudioSource.recorded,
      );
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Son enregistré (aperçu mock)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _publish() async {
    if (_project.slides.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez au moins une photo'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _publishing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    _project.caption = _captionCtrl.text.trim().isEmpty
        ? 'Vidéo créée avec des photos'
        : _captionCtrl.text.trim();
    final clipId = FlowMockData.addPhotoVideoClip(
      projectId: _project.id,
      coverUrl: _project.coverUrl,
      caption: _project.caption,
      author: '@Vous',
      durationSeconds: _project.totalDuration.inSeconds.clamp(2, 60),
    );
    _project.publishedClipId = clipId;
    PhotoVideoStore.instance.save(_project.copy());

    setState(() => _publishing = false);
    if (!mounted) return;
    Navigator.of(context).pop();
    FlowDeepLinkStore.instance.openClip(clipId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vidéo publiée · disponible dans Flow'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 420;

    return Scaffold(
      backgroundColor: const Color(0xFF080A0E),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => FunetBackNavigation.pop(context),
                    icon: const FunetIcon(FunetSymbols.arrowBack),
                  ),
                  Expanded(
                    child: Text(
                      'Vidéo depuis photos',
                      style: FunetTypography.titleLarge().copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 18 : null,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _publishing ? null : _publish,
                    child: Text(
                      _publishing ? '…' : 'Publier',
                      style: const TextStyle(
                        color: FunetColorRoles.activeIndicator,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ColoredBox(
                    color: const Color(0xFF12161C),
                    child: FunetPhotoVideoPlayer(
                      key: _playerKey,
                      project: _project,
                      autoplay: false,
                      showControls: true,
                    ),
                  ),
                ),
              ),
            ),
            _TimelineStrip(
              project: _project,
              onReorder: _reorder,
              onRemove: _removeAt,
              onDuration: (i, d) => setState(() {
                _project.slides[i].duration = d;
              }),
              onAdd: _pickPhotos,
            ),
            _ToolTabs(
              tab: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
            Expanded(
              flex: 3,
              child: AnimatedSwitcher(
                duration: FunetMotion.fast,
                child: KeyedSubtree(
                  key: ValueKey(_tab),
                  child: switch (_tab) {
                    _EditorTab.photos => _PhotosPanel(
                        onAdd: _pickPhotos,
                        count: _project.slides.length,
                      ),
                    _EditorTab.sound => _SoundPanel(
                        track: _project.track,
                        onLibrary: _openMusic,
                        onDevice: _pickDeviceAudio,
                        onRecord: _recordMock,
                        onClear: () => setState(() => _project.track = null),
                        onSyncEqual: () {
                          final t = _project.track;
                          if (t == null || _project.slides.isEmpty) return;
                          setState(() {
                            PhotoVideoMusicCatalog.syncSlidesToTrack(
                              _project.slides,
                              t,
                            );
                          });
                        },
                        onSyncRhythm: () {
                          final t = _project.track;
                          if (t == null || _project.slides.isEmpty) return;
                          setState(() {
                            PhotoVideoMusicCatalog.syncSlidesToRhythm(
                              _project.slides,
                              t,
                            );
                          });
                        },
                      ),
                    _EditorTab.transition => _TransitionPanel(
                        value: _project.transition,
                        onChanged: (v) =>
                            setState(() => _project.transition = v),
                      ),
                    _EditorTab.motion => _MotionPanel(
                        slides: _project.slides,
                        onChanged: () => setState(() {}),
                      ),
                    _EditorTab.preview => _PreviewPanel(
                        captionCtrl: _captionCtrl,
                        onPlay: () => _playerKey.currentState?.play(),
                      ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _EditorTab { photos, sound, transition, motion, preview }

class _ToolTabs extends StatelessWidget {
  const _ToolTabs({required this.tab, required this.onChanged});

  final _EditorTab tab;
  final ValueChanged<_EditorTab> onChanged;

  @override
  Widget build(BuildContext context) {
    const items = [
      (_EditorTab.photos, 'Photos', FunetSymbols.photo),
      (_EditorTab.sound, 'Son', FunetSymbols.musicNote),
      (_EditorTab.transition, 'Transitions', FunetSymbols.animation),
      (_EditorTab.motion, 'Mouvement', FunetSymbols.videocam),
      (_EditorTab.preview, 'Publier', FunetSymbols.checkCircle),
    ];
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final (t, label, icon) in items)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FunetPressable(
                onTap: () => onChanged(t),
                child: AnimatedContainer(
                  duration: FunetMotion.fast,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: tab == t
                        ? FunetColorRoles.brandAccentSoft
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: tab == t
                          ? FunetColorRoles.activeIndicator.withOpacity(0.4)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      FunetIcon(
                        icon,
                        size: 16,
                        color: tab == t
                            ? FunetColorRoles.activeIndicator
                            : FunetColorRoles.neutralIcon,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: FunetTypography.labelMedium(
                          color: tab == t
                              ? FunetColorRoles.activeIndicator
                              : FunetColorRoles.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineStrip extends StatelessWidget {
  const _TimelineStrip({
    required this.project,
    required this.onReorder,
    required this.onRemove,
    required this.onDuration,
    required this.onAdd,
  });

  final PhotoVideoProject project;
  final void Function(int oldIndex, int newIndex) onReorder;
  final ValueChanged<int> onRemove;
  final void Function(int index, Duration d) onDuration;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        buildDefaultDragHandles: false,
        itemCount: project.slides.length + 1,
        onReorder: (o, n) {
          if (o >= project.slides.length) return;
          if (n > project.slides.length) n = project.slides.length;
          onReorder(o, n);
        },
        itemBuilder: (context, i) {
          if (i == project.slides.length) {
            return FunetPressable(
              key: const ValueKey('add-slide'),
              onTap: onAdd,
              child: Container(
                width: 72,
                margin: const EdgeInsets.only(left: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: FunetColorRoles.neutralBorderSubtle,
                  ),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FunetIcon(FunetSymbols.add, color: FunetColorRoles.neutralIcon),
                    SizedBox(height: 4),
                    Text('Ajouter', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            );
          }
          final s = project.slides[i];
          return ReorderableDragStartListener(
            key: ValueKey(s.id),
            index: i,
            child: Container(
              width: 84,
              margin: const EdgeInsets.only(right: 8),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: s.bytes != null
                                ? Image.memory(s.bytes!, fit: BoxFit.cover)
                                : Image.network(
                                    s.networkUrl ?? '',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const ColoredBox(
                                      color: Color(0xFF1A1F28),
                                    ),
                                  ),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => onRemove(i),
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close, size: 12, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      final next = s.duration.inSeconds >= 4
                          ? const Duration(seconds: 1)
                          : Duration(seconds: s.duration.inSeconds + 1);
                      onDuration(i, next);
                    },
                    child: Text(
                      '${s.duration.inSeconds}s',
                      style: FunetTypography.labelSmall(
                        color: FunetColorRoles.activeIndicator,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PhotosPanel extends StatelessWidget {
  const _PhotosPanel({required this.onAdd, required this.count});

  final VoidCallback onAdd;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Text(
          count == 0
              ? 'Sélectionnez une ou plusieurs photos'
              : '$count photo${count > 1 ? 's' : ''} · glissez pour réordonner',
          style: FunetTypography.bodySmall(),
        ),
        const SizedBox(height: 12),
        FunetButton(
          label: count == 0 ? 'Choisir des photos' : 'Ajouter des photos',
          icon: const FunetIcon(FunetSymbols.photo, size: 18),
          expanded: true,
          onPressed: onAdd,
        ),
        const SizedBox(height: 8),
        Text(
          '1 photo = vraie vidéo · plusieurs photos = séquence',
          style: FunetTypography.labelSmall(
            color: FunetColorRoles.tertiaryText,
          ),
        ),
      ],
    );
  }
}

class _SoundPanel extends StatelessWidget {
  const _SoundPanel({
    required this.track,
    required this.onLibrary,
    required this.onDevice,
    required this.onRecord,
    required this.onClear,
    required this.onSyncEqual,
    required this.onSyncRhythm,
  });

  final PhotoVideoTrack? track;
  final VoidCallback onLibrary;
  final VoidCallback onDevice;
  final VoidCallback onRecord;
  final VoidCallback onClear;
  final VoidCallback onSyncEqual;
  final VoidCallback onSyncRhythm;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        if (track != null) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const FunetIcon(
              FunetSymbols.musicNote,
              color: FunetColorRoles.activeIndicator,
            ),
            title: Text(track!.title),
            subtitle: Text('${track!.artist} · ${track!.duration.inSeconds}s'),
            trailing: IconButton(
              onPressed: onClear,
              icon: const FunetIcon(FunetSymbols.close, size: 18),
            ),
          ),
          FunetButton(
            label: 'Synchroniser durées',
            expanded: true,
            variant: FunetButtonVariant.secondary,
            onPressed: onSyncEqual,
          ),
          const SizedBox(height: 8),
          FunetButton(
            label: 'Sync au rythme',
            expanded: true,
            variant: FunetButtonVariant.secondary,
            onPressed: onSyncRhythm,
          ),
          const SizedBox(height: 12),
        ],
        FunetButton(
          label: 'Bibliothèque FUNET',
          expanded: true,
          onPressed: onLibrary,
        ),
        const SizedBox(height: 8),
        FunetButton(
          label: 'Depuis mon appareil',
          expanded: true,
          variant: FunetButtonVariant.secondary,
          onPressed: onDevice,
        ),
        const SizedBox(height: 8),
        FunetButton(
          label: 'Enregistrer',
          expanded: true,
          variant: FunetButtonVariant.secondary,
          onPressed: onRecord,
        ),
      ],
    );
  }
}

class _TransitionPanel extends StatelessWidget {
  const _TransitionPanel({required this.value, required this.onChanged});

  final PhotoVideoTransition value;
  final ValueChanged<PhotoVideoTransition> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (final t in PhotoVideoTransition.values)
          RadioListTile<PhotoVideoTransition>(
            value: t,
            groupValue: value,
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
            title: Text(switch (t) {
              PhotoVideoTransition.fade => 'Fondu',
              PhotoVideoTransition.slide => 'Glissement',
              PhotoVideoTransition.zoom => 'Zoom',
              PhotoVideoTransition.soft => 'Transition douce',
            }),
            activeColor: FunetColorRoles.activeIndicator,
          ),
      ],
    );
  }
}

class _MotionPanel extends StatelessWidget {
  const _MotionPanel({required this.slides, required this.onChanged});

  final List<PhotoVideoSlide> slides;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    if (slides.isEmpty) {
      return const Center(child: Text('Ajoutez des photos d’abord'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: slides.length,
      itemBuilder: (_, i) {
        final s = slides[i];
        return ListTile(
          title: Text('Photo ${i + 1}'),
          subtitle: Text(s.motion.name),
          trailing: DropdownButton<PhotoVideoMotion>(
            value: s.motion,
            dropdownColor: const Color(0xFF1A1F28),
            items: [
              for (final m in PhotoVideoMotion.values)
                DropdownMenuItem(
                  value: m,
                  child: Text(switch (m) {
                    PhotoVideoMotion.none => 'Aucune',
                    PhotoVideoMotion.zoomIn => 'Zoom avant',
                    PhotoVideoMotion.zoomOut => 'Zoom arrière',
                    PhotoVideoMotion.panLeft => 'Pan gauche',
                    PhotoVideoMotion.panRight => 'Pan droite',
                    PhotoVideoMotion.panUp => 'Pan haut',
                    PhotoVideoMotion.panDown => 'Pan bas',
                    PhotoVideoMotion.auto => 'Auto FUNET',
                  }),
                ),
            ],
            onChanged: (v) {
              if (v == null) return;
              s.motion = v;
              onChanged();
            },
          ),
        );
      },
    );
  }
}

class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({
    required this.captionCtrl,
    required this.onPlay,
  });

  final TextEditingController captionCtrl;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        TextField(
          controller: captionCtrl,
          style: const TextStyle(color: Colors.white),
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Légende de la vidéo',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.35)),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        FunetButton(
          label: 'Prévisualiser',
          icon: const FunetIcon(FunetSymbols.playArrow, size: 18),
          expanded: true,
          onPressed: onPlay,
        ),
        const SizedBox(height: 8),
        Text(
          'La prévisualisation reflète le résultat publié dans Flow.',
          style: FunetTypography.labelSmall(
            color: FunetColorRoles.tertiaryText,
          ),
        ),
      ],
    );
  }
}

class _MusicLibrarySheet extends StatefulWidget {
  const _MusicLibrarySheet();

  @override
  State<_MusicLibrarySheet> createState() => _MusicLibrarySheetState();
}

class _MusicLibrarySheetState extends State<_MusicLibrarySheet> {
  final _search = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracks = PhotoVideoMusicCatalog.search(_query);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FunetSheetHeader(
              title: 'Ajouter un son',
              subtitle: 'Bibliothèque FUNET',
            ),
            TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher',
                prefixIcon: const FunetIcon(FunetSymbols.search),
                filled: true,
                fillColor: Colors.white.withOpacity(0.06),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tendances · Populaires',
                style: FunetTypography.labelSmall(),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: tracks.length,
                itemBuilder: (_, i) {
                  final t = tracks[i];
                  return ListTile(
                    leading: const FunetIcon(
                      FunetSymbols.musicNote,
                      color: FunetColorRoles.activeIndicator,
                    ),
                    title: Text(t.title),
                    subtitle:
                        Text('${t.artist} · ${t.duration.inSeconds}s'),
                    onTap: () => Navigator.pop(context, t),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
