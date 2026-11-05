import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/sounds/funet_sound.dart';
import 'package:funet/features/sounds/funet_sound_catalog.dart';
import 'package:funet/features/sounds/funet_sound_draft.dart';

class PublishCreatePage extends StatefulWidget {
  const PublishCreatePage({super.key, required this.type, this.sound});

  final PublishType type;
  final FunetSound? sound;

  static void open(
    BuildContext context,
    PublishType type, {
    FunetSound? sound,
  }) {
    openFunetFullscreen(context, PublishCreatePage(type: type, sound: sound));
  }

  @override
  State<PublishCreatePage> createState() => _PublishCreatePageState();
}

class _PublishCreatePageState extends State<PublishCreatePage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final String _sessionId = 'create-${DateTime.now().microsecondsSinceEpoch}';
  FunetSound? _sound;
  String? _soundError;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _sound = widget.sound;
    if (_sound != null) {
      FunetSoundDraft.select(_sound!, sessionId: _sessionId);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_busy) return;
    final sound = _sound;
    if (sound != null) {
      final fresh = FunetSoundCatalog.resolve(sound);
      if (!fresh.canReuse) {
        setState(() {
          _sound = fresh;
          _soundError =
              'Ce son ne peut plus être réutilisé. La publication n’a pas été créée.';
        });
        return;
      }
    }

    setState(() => _busy = true);
    final caption = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : (_bodyController.text.trim().isNotEmpty
            ? _bodyController.text.trim()
            : widget.type.label);
    try {
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: caption,
        publishType: widget.type,
        soundId: sound?.id,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _soundError = 'La publication n’a pas pu être enregistrée.';
      });
      return;
    }

    if (!mounted) return;
    FunetSoundDraft.clear(sessionId: _sessionId);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    if (navigator.canPop()) navigator.pop();
    messenger?.showSnackBar(
      const SnackBar(
        content: Text(
          'Enregistré dans cette session. Il n’apparaît pas encore dans le fil.',
          key: ValueKey('funet-create-saved'),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: widget.type.label,
      subtitle: 'Création · ${widget.type.description}',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: FunetColorRoles.neutralBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.type.icon,
                  size: 40,
                  color: FunetColorRoles.neutralIcon,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aperçu ${widget.type.label}',
                  style: TextStyle(color: Colors.white.withOpacity(0.6)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_sound != null) ...[
            Text(
              'Son sélectionné : ${_sound!.title}'
              '${_sound!.creatorLabel == null ? '' : ' · ${_sound!.creatorLabel}'}',
              key: const ValueKey('funet-create-sound'),
              style: const TextStyle(color: Colors.white),
            ),
            TextButton(
              onPressed: () {
                FunetSoundDraft.clear(sessionId: _sessionId);
                setState(() {
                  _sound = null;
                  _soundError = null;
                });
              },
              child: const Text('Retirer le son'),
            ),
            if (_soundError != null) ...[
              const SizedBox(height: 4),
              Text(
                _soundError!,
                key: const ValueKey('funet-create-sound-error'),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _titleController,
            style: const TextStyle(color: Colors.white),
            decoration: _fieldDecoration('Titre'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyController,
            minLines: 4,
            maxLines: 8,
            style: const TextStyle(color: Colors.white),
            decoration: _fieldDecoration('Description / contenu'),
          ),
          if (widget.type == PublishType.discovert ||
              widget.type == PublishType.eventAnnouncement) ...[
            const SizedBox(height: 12),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration('Date & heure de l\'événement'),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _publish,
            style: FilledButton.styleFrom(
              backgroundColor: FunetColorRoles.secondaryAction,
              foregroundColor: FunetColorRoles.onSecondaryAction,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Publier'),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
