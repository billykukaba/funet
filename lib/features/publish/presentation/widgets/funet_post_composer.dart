import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/funet_publication_auth.dart';
import 'package:funet/core/publications/funet_publication_identity.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/widgets/home_me_publish_entry.dart';
import 'package:funet/features/publish/models/composer_draft.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/publish/presentation/publish_hub_page.dart';
import 'package:funet/features/publish/presentation/widgets/funet_composer_action_bar.dart';
import 'package:funet/features/publish/presentation/widgets/funet_composer_media_preview.dart';

/// Compositeur de publication FUNET — compact / développé.
///
/// Identité par défaut : compte personnel. Si l’utilisateur possède des
/// Chaînes, un sélecteur explicite permet de publier sous une Chaîne
/// (réinitialisé après chaque envoi — pas de rétention silencieuse).
class FunetPostComposer extends StatefulWidget {
  const FunetPostComposer({super.key});

  @override
  State<FunetPostComposer> createState() => FunetPostComposerState();
}

@visibleForTesting
class FunetPostComposerState extends State<FunetPostComposer> {
  final _textController = TextEditingController();
  final _focus = FocusNode();
  var _expanded = false;
  var _publishing = false;
  var _draft = const ComposerDraft();

  /// null = compte personnel (défaut). Jamais une Chaîne par défaut.
  String? _selectedChannelId;

  @visibleForTesting
  String? get selectedChannelIdForTest => _selectedChannelId;

  @visibleForTesting
  bool get isPersonalIdentityForTest => _selectedChannelId == null;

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
      case FunetComposerAction.omni:
        await _showOmniAssist();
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

  Future<void> _showOmniAssist() async {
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
                  'Assistance Omni',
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

      final actorId = FunetCurrentUserStore.instance.user.id;
      final channelId = _selectedChannelId;

      if (channelId != null) {
        // Re-vérifie juste avant envoi (Chaîne disparue / plus accessible).
        FunetPublicationAuth.requireCanPublishAsChannel(
          actorUserId: actorId,
          channelId: channelId,
        );
      }

      await LocalFunetPublicationStore.instance.createFromComposer(
        text: _draft.text,
        publishType: _draft.selectedType,
        channelId: channelId,
        actorUserId: actorId,
      );

      if (!mounted) return;
      setState(() {
        _publishing = false;
        _draft = const ComposerDraft();
        _textController.clear();
        _expanded = false;
        _selectedChannelId = null; // pas de rétention pour la prochaine pub
        _focus.unfocus();
      });
      final label = channelId == null
          ? 'Publication envoyée sur FUNET'
          : 'Publication envoyée sous l’identité de la Chaîne';
      _toast(label);
    } on FunetPublicationAuthException catch (e) {
      if (!mounted) return;
      setState(() => _publishing = false);
      _toast(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _publishing = false);
      _toast('Échec de l’envoi — brouillon conservé');
    }
  }

  void _selectPersonalIdentity() {
    setState(() => _selectedChannelId = null);
  }

  void _selectChannelIdentity(FunetChannel channel) {
    setState(() => _selectedChannelId = channel.id);
  }

  /// Ouvre le sélecteur ; ignore une fermeture sans choix.
  Future<void> _pickIdentity(List<FunetChannel> owned) async {
    const personalKey = '__personal__';
    final result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: FunetColorRoles.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Publier en tant que',
                  style: TextStyle(
                    color: FunetColorRoles.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ListTile(
                leading: FunetAvatar(
                  userId: FunetCurrentUserStore.instance.user.id,
                  imageUrl:
                      FunetCurrentUserStore.instance.user.profilePicture,
                  size: 40,
                ),
                title: const Text(
                  'Mon compte personnel',
                  style: TextStyle(color: FunetColorRoles.textPrimary),
                ),
                subtitle: Text(
                  '@${FunetCurrentUserStore.instance.user.username}',
                  style: const TextStyle(color: FunetColorRoles.secondaryText),
                ),
                trailing: _selectedChannelId == null
                    ? const FunetIcon(
                        FunetSymbols.check,
                        color: FunetColorRoles.activeIndicator,
                      )
                    : null,
                onTap: () => Navigator.pop(ctx, personalKey),
              ),
              const Divider(height: 1, color: FunetColorRoles.neutralBorderSubtle),
              for (final c in owned)
                ListTile(
                  leading: FunetAvatar(
                    imageUrl: FunetPublicationIdentity.channelAvatarUrl(c),
                    size: 40,
                  ),
                  title: Text(
                    c.name,
                    style: const TextStyle(color: FunetColorRoles.textPrimary),
                  ),
                  subtitle: Text(
                    '${c.handleDisplay} · Chaîne FUNET',
                    style: const TextStyle(color: FunetColorRoles.secondaryText),
                  ),
                  trailing: _selectedChannelId == c.id
                      ? const FunetIcon(
                          FunetSymbols.check,
                          color: FunetColorRoles.activeIndicator,
                        )
                      : null,
                  onTap: () => Navigator.pop(ctx, c.id),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted || result == null) return;
    if (result == personalKey) {
      _selectPersonalIdentity();
    } else {
      final channel = owned.where((c) => c.id == result).firstOrNull;
      if (channel != null) _selectChannelIdentity(channel);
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

  Widget _identityChip({
    required List<FunetChannel> owned,
    required FunetChannel? selectedChannel,
  }) {
    final label = selectedChannel == null
        ? 'Mon compte personnel'
        : selectedChannel.name;
    final subtitle = selectedChannel == null
        ? 'Identité personnelle'
        : 'Chaîne FUNET · ${selectedChannel.handleDisplay}';
    final avatarUrl = selectedChannel == null
        ? FunetCurrentUserStore.instance.user.profilePicture
        : FunetPublicationIdentity.channelAvatarUrl(selectedChannel);

    return Semantics(
      button: true,
      label: 'Identité de publication : $label',
      child: InkWell(
        key: const Key('composer_identity_selector'),
        onTap: () => _pickIdentity(owned),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: FunetColorRoles.surfaceSecondary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
          ),
          child: Row(
            children: [
              FunetAvatar(
                userId: selectedChannel == null
                    ? FunetCurrentUserStore.instance.user.id
                    : null,
                imageUrl: avatarUrl,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: FunetColorRoles.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: FunetColorRoles.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const FunetIcon(
                FunetSymbols.chevronRight,
                size: 18,
                color: FunetColorRoles.neutralIcon,
              ),
            ],
          ),
        ),
      ),
    );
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
    final channelRepo = LocalFunetChannelRepository.instance;

    return ListenableBuilder(
      listenable: channelRepo,
      builder: (context, _) {
        // Identités publiables uniquement : Chaînes actives du propriétaire.
        final owned = channelRepo
            .listByOwner(user.id)
            .where((c) => c.isActive)
            .toList(growable: false);
        // Si la Chaîne sélectionnée n’existe plus / inactive, retomber sur
        // personnel — sans publier silencieusement sous une autre identité.
        FunetChannel? selectedChannel;
        if (_selectedChannelId != null) {
          selectedChannel = owned
              .where((c) => c.id == _selectedChannelId)
              .firstOrNull;
          if (selectedChannel == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _selectedChannelId != null) {
                setState(() => _selectedChannelId = null);
              }
            });
          }
        }

        // Avatar d’en-tête : identité choisie (explicite).
        final headerAvatarUrl = selectedChannel == null
            ? user.profilePicture
            : FunetPublicationIdentity.channelAvatarUrl(selectedChannel);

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
                      border: Border.all(
                        color: FunetColorRoles.neutralBorderSubtle,
                      ),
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
                                userId: selectedChannel == null
                                    ? user.id
                                    : null,
                                imageUrl: headerAvatarUrl,
                                size: FunetAvatarSizes.l,
                                onTap: selectedChannel == null
                                    ? () => ProfileNavigation.openUser(
                                          context,
                                          user,
                                        )
                                    : null,
                                semanticLabel: selectedChannel == null
                                    ? 'Ouvrir mon profil'
                                    : 'Identité Chaîne ${selectedChannel.name}',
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
                                    cursorColor:
                                        FunetColorRoles.activeIndicator,
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText:
                                          'À quoi penses-tu aujourd’hui ?',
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
                          if (owned.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _identityChip(
                              owned: owned,
                              selectedChannel: selectedChannel,
                            ),
                          ],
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
                            const HomeMePublishEntry(),
                            const SizedBox(width: 8),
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
                            const HomeMePublishEntry(),
                            const SizedBox(width: 8),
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
      },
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
