import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/user/funet_username.dart';
import 'package:funet/core/widgets/funet_fullscreen_scaffold.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key, this.onRegistered});

  final VoidCallback? onRegistered;

  static void open(BuildContext context, {VoidCallback? onRegistered}) {
    openFunetFullscreen(
      context,
      CreateAccountPage(onRegistered: onRegistered),
    );
  }

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _city = TextEditingController();
  String _country = 'Sierra Leone';
  String _theme = 'FUNET Dark';
  final Set<String> _interests = {'Flow', 'Fusion'};
  var _usernameTouched = false;

  @override
  void initState() {
    super.initState();
    _displayName.addListener(_onDisplayNameChanged);
  }

  void _onDisplayNameChanged() {
    if (_usernameTouched) return;
    final suggestion = FunetUsername.generateUsername(_displayName.text);
    _username.value = TextEditingValue(
      text: suggestion,
      selection: TextSelection.collapsed(offset: suggestion.length),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _displayName.removeListener(_onDisplayNameChanged);
    _displayName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _city.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onRegistered?.call();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Compte FUNET créé — bienvenue ${FunetUsername.formatHandle(_username.text)} !',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewHandle = FunetUsername.formatHandle(_username.text);

    return FunetFullscreenScaffold(
      title: 'Créer un compte',
      subtitle: 'Rejoignez l\'écosystème FUNET',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: FunetColorRoles.neutralSurfaceStrong,
                    child: FunetIcon(
                      FunetSymbols.person,
                      size: 48,
                      color: FunetColorRoles.neutralIcon,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: FunetColorRoles.neutralSurfaceStrong,
                      child: const FunetIcon(
                        FunetSymbols.photo,
                        size: 16,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _field(_displayName, 'Nom affiché', FunetSymbols.person),
            const SizedBox(height: 12),
            TextFormField(
              controller: _username,
              style: const TextStyle(color: Colors.white),
              onChanged: (_) {
                _usernameTouched = true;
                setState(() {});
              },
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Champ requis';
                if (!FunetUsername.isUsernameValid(value)) {
                  return 'Identifiant invalide (3–24, a-z 0-9 . _)';
                }
                if (!FunetUsername.isUsernameAvailable(value)) {
                  return 'Identifiant déjà pris — essayez une variante';
                }
                return null;
              },
              decoration: _decoration('Identifiant').copyWith(
                prefixIcon: Icon(
                  FunetSymbols.alternateEmail,
                  color: FunetColorRoles.neutralIcon,
                ),
                prefixText: '@',
                prefixStyle: TextStyle(
                  color: FunetColorRoles.secondaryText,
                  fontWeight: FontWeight.w600,
                ),
                helperText: 'Affiché comme $previewHandle',
                helperStyle: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _field(_email, 'E-mail', FunetSymbols.mail),
            const SizedBox(height: 12),
            _field(_password, 'Mot de passe', FunetSymbols.lock, obscure: true),
            const SizedBox(height: 12),
            _field(_city, 'Ville', FunetSymbols.locationCity),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _country,
              dropdownColor: const Color(0xFF141418),
              decoration: _decoration('Pays'),
              items: const [
                DropdownMenuItem(
                  value: 'Sierra Leone',
                  child: Text('Sierra Leone'),
                ),
                DropdownMenuItem(value: 'France', child: Text('France')),
                DropdownMenuItem(value: 'USA', child: Text('USA')),
                DropdownMenuItem(value: 'Japan', child: Text('Japan')),
              ],
              onChanged: (v) => setState(() => _country = v ?? _country),
            ),
            const SizedBox(height: 16),
            Text(
              'Centres d\'intérêt',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: FunetColorRoles.secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in [
                  'Chat',
                  'Flow',
                  'Fusion',
                  'FuText',
                  'Discovert',
                  'Live',
                ])
                  FilterChip(
                    label: Text(tag),
                    selected: _interests.contains(tag),
                    onSelected: (s) => setState(() {
                      if (s) {
                        _interests.add(tag);
                      } else {
                        _interests.remove(tag);
                      }
                    }),
                    selectedColor: FunetColorRoles.neutralSurfaceStrong,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _theme,
              dropdownColor: const Color(0xFF141418),
              decoration: _decoration('Thème préféré'),
              items: const [
                DropdownMenuItem(
                  value: 'FUNET Dark',
                  child: Text('FUNET Dark'),
                ),
                DropdownMenuItem(value: 'Neon Cyan', child: Text('Neon Cyan')),
              ],
              onChanged: (v) => setState(() => _theme = v ?? _theme),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Créer mon compte'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextFormField(
      controller: c,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
      decoration: _decoration(label).copyWith(
        prefixIcon: Icon(icon, color: FunetColorRoles.neutralIcon),
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.55)),
      filled: true,
      fillColor: Colors.white.withOpacity(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
