import 'package:flutter/material.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_exceptions.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/user/funet_username.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

/// Formulaire minimal de création d’une Chaîne FUNET.
///
/// Identité propriétaire : [FunetCurrentUserStore] (utilisateur mock actuel).
class CreateChannelPage extends StatefulWidget {
  const CreateChannelPage({super.key});

  @override
  State<CreateChannelPage> createState() => _CreateChannelPageState();
}

class _CreateChannelPageState extends State<CreateChannelPage> {
  final _nameCtrl = TextEditingController();
  final _handleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  var _loading = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _handleCtrl.dispose();
    _descCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
      _fieldErrors = {};
    });

    final ownerId = FunetCurrentUserStore.instance.user.id;
    final repo = LocalFunetChannelRepository.instance;

    try {
      final channel = await repo.create(
        ownerUserId: ownerId,
        name: _nameCtrl.text,
        handle: _handleCtrl.text,
        description: _descCtrl.text,
        category: _categoryCtrl.text.trim().isEmpty
            ? null
            : _categoryCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(channel);
    } on FunetChannelValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _fieldErrors = e.fieldErrors;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Création impossible. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FunetFullscreenScaffold(
      title: 'Créer une Chaîne',
      subtitle: 'Distincte de votre profil personnel',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Une Chaîne FUNET présente une activité, une marque ou un espace '
            'professionnel. Les visiteurs s’abonnent — ils ne « suivent » pas '
            'comme un compte personnel.',
            style: FunetTypography.bodyMedium(
              color: FunetColorRoles.secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Identité utilisée (mock) : '
            '${FunetCurrentUserStore.instance.user.handle}',
            style: FunetTypography.labelSmall(
              color: FunetColorRoles.secondaryText,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameCtrl,
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Nom de la Chaîne',
              errorText: _fieldErrors[FunetChannelValidation.nameKey],
            ),
            onChanged: (_) {
              if (_handleCtrl.text.trim().isEmpty) {
                final suggestion =
                    FunetUsername.normalizeUsername(_nameCtrl.text);
                if (suggestion.isNotEmpty) {
                  _handleCtrl.value = TextEditingValue(
                    text: suggestion,
                    selection: TextSelection.collapsed(
                      offset: suggestion.length,
                    ),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _handleCtrl,
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Identifiant',
              prefixText: '@',
              helperText: '3–24 caractères, lettres / chiffres / . _',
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
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Catégorie (facultatif)',
              hintText: 'ex. Design, Commerce, Sport',
            ),
            onSubmitted: (_) {
              if (!_loading) _submit();
            },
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
                : const Text('Créer la Chaîne'),
          ),
        ],
      ),
    );
  }
}
