import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/publish/models/composer_draft.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/publish/presentation/publish_hub_page.dart';
import 'package:funet/features/publish/presentation/widgets/funet_composer_action_bar.dart';
import 'package:funet/features/publish/presentation/widgets/funet_composer_media_preview.dart';

/// Compositeur de publication FUNET — compact / développé.
class FunetPostComposer extends StatefulWidget {
  const FunetPostComposer({super.key});

  @override
  State<FunetPostComposer> createState() => _FunetPostComposerState();
}

class _FunetPostComposerState extends State<FunetPostComposer> {
  final _textController = TextEditingController();
  final _focus = FocusNode();
  var _expanded = false;
  var _publishing = false;
  var _draft = const ComposerDraft();

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
    _focus.addListener(() {
      if (_focus.hasFocus && !_expanded) {
        setState(() => _expanded = true);
      }
    });
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _draft = _draft.copyWith(text: _textController.text);
    });
  }

  void _expand() {
    if (_expanded) return;
    setState(() => _expanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  Future<void> _pickMedia(ComposerAttachmentKind kind) async {
    final type = switch (kind) {
      ComposerAttachmentKind.photo => FileType.image,
      ComposerAttachmentKind.video => FileType.video,
      ComposerAttachmentKind.audio => FileType.audio,
    };
    final result = await FilePicker.platform.pickFiles(
      type: type,
      withData: true,
      allowMultiple: kind == ComposerAttachmentKind.photo,
    );
    if (result == null || result.files.isEmpty || !mounted) return;

    final next = <ComposerAttachment>[..._draft.attachments];
    for (final f in result.files) {
      next.add(
        ComposerAttachment(
          id: '${kind.name}-${f.name}-${DateTime.now().microsecondsSinceEpoch}',
          kind: kind,
          bytes: f.bytes,
          name: f.name,
          durationLabel: kind == ComposerAttachmentKind.video
              ? '0:42'
              : kind == ComposerAttachmentKind.audio
                  ? '0:18'
                  : null,
        ),
      );
    }
    setState(() {
      _expanded = true;
      _draft = _draft.copyWith(
        attachments: next,
        selectedType: switch (kind) {
          ComposerAttachmentKind.photo => PublishType.photo,
          ComposerAttachmentKind.video => PublishType.video,
          ComposerAttachmentKind.audio => PublishType.fuText,
        },
      );
    });
  }

  void _removeAttachment(String id) {
    setState(() {
      final next = _draft.attachments.where((a) => a.id != id).toList();
      _draft = _draft.copyWith(
        attachments: next,
        clearType: next.isEmpty && !_draft.hasText,
      );
    });
  }

  Future<void> _onAction(FunetComposerAction action) async {
    _expand();
    switch (action) {
      case FunetComposerAction.photo:
        await _pickMedia(ComposerAttachmentKind.photo);
      case FunetComposerAction.video:
        await _pickMedia(ComposerAttachmentKind.video);
      case FunetComposerAction.audio:
        await _pickMedia(ComposerAttachmentKind.audio);
      case FunetComposerAction.fuwrite:
        setState(() {
          _draft = _draft.copyWith(selectedType: PublishType.fuText);
        });
        _focus.requestFocus();
      case FunetComposerAction.live:
        await _confirmThen(
          title: 'Préparer un Live ?',
          body: 'Tu vas ouvrir la préparation Live FUNET.',
          onConfirm: () =>
              PublishCreatePage.open(context, PublishType.liveAnnouncement),
        );
      case FunetComposerAction.fusion:
        await _confirmThen(
          title: 'Démarrer une Fusion ?',
          body: 'Tu vas ouvrir le flux de création Fusion.',
          onConfirm: () => FusionSetupPage.open(context),
        );
      case FunetComposerAction.location:
        setState(() {
          _draft = _draft.copyWith(locationLabel: 'Kinshasa, RDC');
        });
        _toast('Localisation ajoutée (mock)');
      case FunetComposerAction.emoji:
        _insertText(' ✨');
      case FunetComposerAction.event:
        PublishCreatePage.open(context, PublishType.eventAnnouncement);
      case FunetComposerAction.more:
        await _showMoreActions();
      case FunetComposerAction.jarvis:
        await _showJarvisAssist();
    }
  }

  Future<void> _showMoreActions() async {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 600) {
      PublishHubPage.open(context);
      return;
    }
    final choice = await showFunetBottomSheet<FunetComposerAction>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Créer sur FUNET',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 8),
                for (final a in const [
                  FunetComposerAction.live,
                  FunetComposerAction.fusion,
                  FunetComposerAction.location,
                  FunetComposerAction.emoji,
                  FunetComposerAction.event,
                ])
                  ListTile(
                    leading:
                        FunetIcon(a.icon, color: FunetColorRoles.neutralIcon),
                    title: Text(a.label),
                    onTap: () => Navigator.pop(ctx, a),
                  ),
                ListTile(
                  leading: const FunetIcon(
                    FunetSymbols.add,
                    color: FunetColorRoles.neutralIcon,
                  ),
                  title: const Text('Tous les formats'),
                  onTap: () {
                    Navigator.pop(ctx);
                    PublishHubPage.open(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (choice != null && mounted) await _onAction(choice);
  }

  void _insertText(String value) {
    final t = _textController.text;
    final sel = _textController.selection;
    final start = sel.isValid ? sel.start : t.length;
    final end = sel.isValid ? sel.end : t.length;
    final next = t.replaceRange(start, end, value);
    _textController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + value.length),
    );
  }

  Future<void> _confirmThen({
    required String title,
    required String body,
    required VoidCallback onConfirm,
  }) async {
    final ok = await showFunetDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FunetColorRoles.surfaceElevated,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) onConfirm();
  }

  Future<void> _pickVisibility() async {
    final next = await showFunetBottomSheet<ComposerVisibility>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: _OptionSheet<ComposerVisibility>(
          title: 'Qui peut voir cette publication ?',
          values: ComposerVisibility.values,
          selected: _draft.visibility,
          labelOf: (v) => v.label,
        ),
      ),
    );
    if (next != null && mounted) {
      setState(() => _draft = _draft.copyWith(visibility: next));
    }
  }

  Future<void> _pickReplyPermission() async {
    final next = await showFunetBottomSheet<ComposerReplyPermission>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: _OptionSheet<ComposerReplyPermission>(
          title: 'Qui peut répondre ?',
          values: ComposerReplyPermission.values,
          selected: _draft.replyPermission,
          labelOf: (v) => v.label,
        ),
      ),
    );
    if (next != null && mounted) {
      setState(() => _draft = _draft.copyWith(replyPermission: next));
    }
  }

  Future<void> _showJarvisAssist() async {
    await showFunetBottomSheet<void>(
      context: context,
      builder: (ctx) => FunetBottomSheetShell(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Assistance Jarvis',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                ),
                const SizedBox(height: 8),
                for (final label in const [
                  'Dicter',
                  'Corriger le texte',
                  'Reformuler',
                  'Résumer',
                  'Traduire',
                  'Générer une légende',
                  'Améliorer le ton',
                ])
                  ListTile(
                    enabled: false,
                    leading: const FunetIcon(
                      FunetSymbols.graphicEq,
                      color: FunetColorRoles.neutralIcon,
                    ),
                    title: Text(label),
                    subtitle: const Text(
                      'Bientôt disponible',
                      style: TextStyle(
                        fontSize: 12,
                        color: FunetColorRoles.tertiaryText,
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

  Future<void> _publish() async {
    if (!_draft.canPublish || _publishing) return;
    setState(() => _publishing = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      // Mock : échec si le texte commence par « fail » (brouillon conservé).
      if (_draft.text.trim().toLowerCase().startsWith('fail')) {
        throw StateError('Envoi impossible');
      }
      setState(() {
        _publishing = false;
        _draft = const ComposerDraft();
        _textController.clear();
        _expanded = false;
        _focus.unfocus();
      });
      _toast('Publication envoyée sur FUNET');
    } catch (_) {
      if (!mounted) return;
      setState(() => _publishing = false);
      _toast('Échec de l’envoi — brouillon conservé');
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Color _counterColor(int len, int max) {
    if (len > max) return FunetColorRoles.destructiveAction;
    if (len > max * 0.9) return FunetColorRoles.warningState;
    return FunetColorRoles.tertiaryText;
  }

  @override
  Widget build(BuildContext context) {
    final user = MockData.currentUser;
    final len = _draft.text.length;
    final max = _draft.characterLimit;
    final showCounter = len >= 40 || _draft.selectedType == PublishType.fuText;
    final minLines =
        _expanded ? (_draft.selectedType == PublishType.fuText ? 5 : 3) : 1;
    final duration = FunetMotion.duration(context, FunetMotion.medium);

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter, control: true):
                  _publish,
              const SingleActivator(LogicalKeyboardKey.enter, meta: true):
                  _publish,
            },
            child: Focus(
              autofocus: false,
              child: AnimatedContainer(
                duration: duration,
                curve: FunetMotion.curve(context),
                padding: EdgeInsets.fromLTRB(
                  FunetSpacing.m,
                  FunetSpacing.m,
                  FunetSpacing.m,
                  _expanded ? FunetSpacing.m : FunetSpacing.s,
                ),
                decoration: BoxDecoration(
                  color: FunetColorRoles.surfaceElevated,
                  borderRadius: BorderRadius.circular(22),
                  border:
                      Border.all(color: FunetColorRoles.neutralBorderSubtle),
                ),
                child: AnimatedSize(
                  duration: duration,
                  curve: FunetMotion.curve(context),
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FunetAvatar(
                            userId: user.id,
                            imageUrl: user.profilePicture,
                            size: FunetAvatarSizes.l,
                            onTap: () =>
                                ProfileNavigation.openUser(context, user),
                            semanticLabel: 'Ouvrir mon profil',
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Semantics(
                              textField: true,
                              label: 'Zone de saisie de publication',
                              child: TextField(
                                controller: _textController,
                                focusNode: _focus,
                                onTap: _expand,
                                minLines: minLines,
                                maxLines: _expanded ? 12 : 2,
                                style: const TextStyle(
                                  color: FunetColorRoles.textPrimary,
                                  fontSize: 15.5,
                                  height: 1.35,
                                ),
                                cursorColor: FunetColorRoles.activeIndicator,
                                decoration: InputDecoration(
                                  isDense: true,
                                  hintText: _expanded
                                      ? 'À quoi penses-tu aujourd’hui ?'
                                      : 'À quoi penses-tu aujourd’hui ?',
                                  helperText: _expanded
                                      ? 'Partage un texte, une photo, une vidéo ou un Fuwrite…'
                                      : null,
                                  helperStyle: const TextStyle(
                                    color: FunetColorRoles.tertiaryText,
                                    fontSize: 12,
                                  ),
                                  hintStyle: const TextStyle(
                                    color: FunetColorRoles.tertiaryText,
                                    fontSize: 15,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_expanded) ...[
                        if (_draft.locationLabel != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const FunetIcon(
                                FunetSymbols.locationOn,
                                size: 16,
                                color: FunetColorRoles.activeIndicator,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _draft.locationLabel!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: FunetColorRoles.secondaryText,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Retirer la localisation',
                                onPressed: () => setState(
                                  () => _draft =
                                      _draft.copyWith(clearLocation: true),
                                ),
                                icon: const FunetIcon(
                                  FunetSymbols.close,
                                  size: 16,
                                  color: FunetColorRoles.neutralIcon,
                                ),
                              ),
                            ],
                          ),
                        ],
                        FunetComposerMediaPreview(
                          attachments: _draft.attachments,
                          onRemove: _removeAttachment,
                          onReplace: (id) async {
                            final a = _draft.attachments
                                .where((e) => e.id == id)
                                .firstOrNull;
                            if (a == null) return;
                            _removeAttachment(id);
                            await _pickMedia(a.kind);
                          },
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Semantics(
                              button: true,
                              label: _draft.visibility.semanticsLabel,
                              child: FunetComposerChip(
                                icon: FunetSymbols.publicGlobe,
                                label: _draft.visibility.label,
                                onTap: _pickVisibility,
                              ),
                            ),
                            Semantics(
                              button: true,
                              label: _draft.replyPermission.label,
                              child: FunetComposerChip(
                                icon: FunetSymbols.chat,
                                label: _draft.replyPermission.shortLabel,
                                onTap: _pickReplyPermission,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                            height: 1, color: FunetColorRoles.divider),
                        const SizedBox(height: 6),
                        FunetComposerActionBar(
                          onAction: _onAction,
                          activeType: _draft.selectedType,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (showCounter)
                              Text(
                                '$len / $max',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _counterColor(len, max),
                                ),
                              ),
                            const Spacer(),
                            if (_publishing)
                              const Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: FunetLoader.compact(),
                              ),
                            FunetButton(
                              label: 'Publier',
                              compact: true,
                              loading: _publishing,
                              onPressed: _draft.canPublish && !_publishing
                                  ? _publish
                                  : null,
                              variant: FunetButtonVariant.secondary,
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            FunetComposerActionButton(
                              action: FunetComposerAction.photo,
                              onPressed: () =>
                                  _onAction(FunetComposerAction.photo),
                            ),
                            FunetComposerActionButton(
                              action: FunetComposerAction.video,
                              onPressed: () =>
                                  _onAction(FunetComposerAction.video),
                            ),
                            FunetComposerActionButton(
                              action: FunetComposerAction.fuwrite,
                              onPressed: () =>
                                  _onAction(FunetComposerAction.fuwrite),
                            ),
                            const Spacer(),
                            const FunetButton(
                              label: 'Publier',
                              compact: true,
                              onPressed: null,
                              variant: FunetButtonVariant.secondary,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 8),
            for (final v in values)
              ListTile(
                title: Text(labelOf(v)),
                trailing: v == selected
                    ? const FunetIcon(
                        FunetSymbols.check,
                        color: FunetColorRoles.activeIndicator,
                      )
                    : null,
                onTap: () => Navigator.pop(context, v),
              ),
          ],
        ),
      ),
    );
  }
}
