import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/auth/assistance/auth_assistant.dart';
import 'package:funet/features/auth/presentation/create_account_page.dart';
import 'package:funet/features/auth/presentation/widgets/auth_login_assistant.dart';
import 'package:funet/features/auth/presentation/widgets/auth_preview_carousel.dart';
import 'package:funet/features/auth/presentation/widgets/login_intro_animation.dart';
import 'package:funet/features/root/presentation/root_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _authenticated = false;
  bool _obscureCode = true;
  String? _lastError;

  final _loginKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();
  final _identifierFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated) {
      return const RootPage();
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF05060A), Color(0xFF111321), Color(0xFF181b33)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 96),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 460 : constraints.maxWidth,
                        ),
                        child: _buildContent(),
                      ),
                    ),
                  ),
                  AuthLoginAssistant(
                    contextInfo: AuthAssistantContext(
                      hasIdentifier:
                          _identifierController.text.trim().isNotEmpty,
                      hasPassword: _codeController.text.length >= 5,
                      lastError: _lastError,
                    ),
                    onSuggestedAction: _onAssistantAction,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _onAssistantAction(String action) {
    switch (action) {
      case 'open_create_account':
        CreateAccountPage.open(
          context,
          onRegistered: () => setState(() => _authenticated = true),
        );
      case 'focus_password':
        _passwordFocus.requestFocus();
      case 'focus_login':
        if (_identifierController.text.trim().isEmpty) {
          _identifierFocus.requestFocus();
        } else {
          _passwordFocus.requestFocus();
        }
    }
  }

  Widget _buildContent() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _loginKey,
        child: LoginIntroAnimation(
          children: [
            // Logo
            Text('FUNET', style: theme.textTheme.displaySmall),
            // Nom / baseline
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Communication • Contenu • Fusion',
                style: theme.textTheme.titleMedium,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: AuthPreviewCarousel(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                'Welcome to FUNET',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Connectez-vous pour rejoindre le flux mondial, les appels Fusion et vos communautés.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
            ),
            // Champ Email / identifiant
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: TextFormField(
                controller: _identifierController,
                focusNode: _identifierFocus,
                style: const TextStyle(fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  labelText: 'Username, Gmail ou Numéro',
                  prefixIcon: const Icon(FunetSymbols.person),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.04),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un identifiant';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
            ),
            // Mot de passe
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: TextFormField(
                controller: _codeController,
                focusNode: _passwordFocus,
                obscureText: _obscureCode,
                decoration: InputDecoration(
                  labelText: 'Mot de passe / Code',
                  prefixIcon: const Icon(FunetSymbols.lock),
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _obscureCode = !_obscureCode),
                    icon: Icon(
                      _obscureCode
                          ? FunetSymbols.visibilityOff
                          : FunetSymbols.visibility,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.04),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                validator: (value) {
                  final text = value ?? '';
                  if (text.length < 5) {
                    return 'Le code doit contenir au moins 5 caractères';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
            ),
            // Bouton Connexion
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _tryLogin,
                  child: const Text('Se connecter'),
                ),
              ),
            ),
            // Créer un compte
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: SizedBox(
                height: 50,
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: theme.colorScheme.secondary.withOpacity(0.9),
                      width: 1.4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    CreateAccountPage.open(
                      context,
                      onRegistered: () =>
                          setState(() => _authenticated = true),
                    );
                  },
                  child: const Text('Créer un compte'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _tryLogin() {
    final ok = _loginKey.currentState?.validate() ?? false;
    if (ok) {
      setState(() {
        _lastError = null;
        _authenticated = true;
      });
      return;
    }
    setState(() {
      _lastError = 'Identifiant ou mot de passe invalide';
    });
  }
}
