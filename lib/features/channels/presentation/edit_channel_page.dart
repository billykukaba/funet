import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_exceptions.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

/// Édition des infos de base — refus métier si non propriétaire.
class EditChannelPage extends StatefulWidget {
  const EditChannelPage({super.key, required this.channelId});

  final String channelId;

  @override
  State<EditChannelPage> createState() => _EditChannelPageState();
}

class _EditChannelPageState extends State<EditChannelPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _handleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _categoryCtrl;

  FunetChannel? _channel;
  var _loading = false;
  var _forbidden = false;
  var _missing = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    final repo = LocalFunetChannelRepository.instance;
    final channel = repo.getById(widget.channelId);
    final actor = FunetCurrentUserStore.instance.user.id;
    if (channel == null) {
      _missing = true;
      _nameCtrl = TextEditingController();
      _handleCtrl = TextEditingController();
      _descCtrl = TextEditingController();
      _categoryCtrl = TextEditingController();
      return;
    }
    if (!channel.isOwnedBy(actor)) {
      _forbidden = true;
      _channel = channel;
      _nameCtrl = TextEditingController();
      _handleCtrl = TextEditingController();
      _descCtrl = TextEditingController();
      _categoryCtrl = TextEditingController();
      return;
    }
    _channel = channel;
    _nameCtrl = TextEditingController(text: channel.name);
    _handleCtrl = TextEditingController(text: channel.handle);
    _descCtrl = TextEditingController(text: channel.description);
    _categoryCtrl = TextEditingController(text: channel.category ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _handleCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final existing = _channel;
    if (existing == null) return;

    setState(() {
      _loading = true;
      _error = null;
      _fieldErrors = {};
    });

    final actor = FunetCurrentUserStore.instance.user.id;
    final repo = LocalFunetChannelRepository.instance;
    final next = existing.copyWith(
      name: _nameCtrl.text,
      handle: _handleCtrl.text,
      description: _descCtrl.text,
      category:
          _categoryCtrl.text.trim().isEmpty ? null : _categoryCtrl.text.trim(),
      clearCategory: _categoryCtrl.text.trim().isEmpty,
    );

    try {
      final updated = await repo.update(next, actorUserId: actor);
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on FunetChannelForbiddenException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _forbidden = true;
        _error = e.message;
      });
    } on FunetChannelValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _fieldErrors = e.fieldErrors;
        _error = e.message;
      });
    } on FunetChannelNotFoundException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _missing = true;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Enregistrement impossible. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_missing) {
      return FunetFullscreenScaffold(
        title: 'Modifier la Chaîne',
        body: Center(
          child: Text(
            'Chaîne introuvable.',
            style: FunetTypography.bodyMedium(
              color: FunetColorRoles.secondaryText,
            ),
          ),
        ),
      );
    }

    if (_forbidden) {
      return FunetFullscreenScaffold(
        title: 'Modifier la Chaîne',
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Text(
              _error ?? 'Vous n’êtes pas autorisé à modifier cette Chaîne.',
              textAlign: TextAlign.center,
              style: FunetTypography.bodyMedium(
                color: FunetColorRoles.secondaryText,
              ),
            ),
          ),
        ),
      );
    }

    return FunetFullscreenScaffold(
      title: 'Modifier la Chaîne',
      subtitle: _channel?.handleDisplay,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          TextField(
            controller: _nameCtrl,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: 'Nom de la Chaîne',
              errorText: _fieldErrors[FunetChannelValidation.nameKey],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _handleCtrl,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: 'Identifiant',
              prefixText: '@',
              errorText: _fieldErrors[FunetChannelValidation.handleKey],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            enabled: !_loading,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: 'Description',
              errorText: _fieldErrors[FunetChannelValidation.descriptionKey],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _categoryCtrl,
            enabled: !_loading,
            decoration: const InputDecoration(
              labelText: 'Catégorie (facultatif)',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: FunetTypography.bodyMedium(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
