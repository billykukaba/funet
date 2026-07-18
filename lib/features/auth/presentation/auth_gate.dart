import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/auth/presentation/create_account_page.dart';
import 'package:funet/features/auth/presentation/widgets/auth_preview_carousel.dart';
import 'package:funet/features/root/presentation/root_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _authenticated = false;
  bool _obscureCode = true;

  final _loginKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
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
              final content = _buildContent();

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWide ? 460 : constraints.maxWidth,
                      ),
                      child: content,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FUNET', style: theme.textTheme.displaySmall),
          const SizedBox(height: 4),
          Text(
            'Communication • Contenu • Fusion',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          const AuthPreviewCarousel(),
          const SizedBox(height: 24),
          Text(
            'Welcome to FUNET',
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Connectez-vous pour rejoindre le flux mondial, les appels Fusion et vos communautés.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: Colors.white.withOpacity(0.75)),
          ),
          const SizedBox(height: 24),
          _buildLoginForm(),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    final theme = Theme.of(context);

    return Form(
      key: _loginKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _identifierController,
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
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _codeController,
            obscureText: _obscureCode,
            decoration: InputDecoration(
              labelText: 'Mot de passe / Code',
              prefixIcon: const Icon(FunetSymbols.lock),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscureCode = !_obscureCode),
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
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                if (_loginKey.currentState?.validate() ?? false) {
                  setState(() => _authenticated = true);
                }
              },
              child: const Text('Se connecter'),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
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
                  onRegistered: () => setState(() => _authenticated = true),
                );
              },
              child: const Text('Créer un compte'),
            ),
          ),
        ],
      ),
    );
  }
}
