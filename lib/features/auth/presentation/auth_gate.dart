import 'package:flutter/material.dart';
import 'package:funet/core/branding/funet_brand_assets.dart';
import 'package:funet/core/omni/widgets/omni_face_avatar.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/features/auth/assistance/auth_assistant.dart';
import 'package:funet/features/auth/funet_auth_session.dart';
import 'package:funet/features/auth/presentation/create_account_page.dart';
import 'package:funet/features/auth/presentation/widgets/auth_login_assistant.dart';
import 'package:funet/features/auth/presentation/widgets/login_intro_animation.dart';
import 'package:funet/features/root/presentation/root_page.dart';

/// Salutation écrite OMNI — affichage UI uniquement (pas de TTS dans cette phase).
const kAuthOmniGreeting = 'Bonjour, bienvenue sur FUNET. Je suis OMNI. '
    'Je peux vous aider à vous connecter ou à créer votre compte.';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    @visibleForTesting this.authenticatedChild,
  });

  /// Remplace [RootPage] en tests uniquement — production utilise toujours RootPage.
  @visibleForTesting
  final Widget? authenticatedChild;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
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
    return ListenableBuilder(
      listenable: FunetAuthSession.instance,
      builder: (context, _) {
        if (FunetAuthSession.instance.isAuthenticated) {
          return widget.authenticatedChild ?? const RootPage();
        }
        return _buildLogin(context);
      },
    );
  }

  Widget _buildLogin(BuildContext context) {
    return Scaffold(
      backgroundColor: FunetColors.background,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              FunetColors.background,
              Color(0xFF050B12),
              Color(0xFF07111A),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(24, 16, 24, 96 + bottomInset),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWide ? 440 : constraints.maxWidth,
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
          onRegistered: () => FunetAuthSession.instance.signIn(),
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
    return Form(
      key: _loginKey,
      child: LoginIntroAnimation(
        children: [
          const _AuthBrandHeader(),
          const SizedBox(height: 20),
          const _OmniPresenceCard(),
          const SizedBox(height: 28),
          Text(
            'Connexion',
            style: TextStyle(
              color: FunetColorRoles.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Accédez à votre compte FUNET',
            style: TextStyle(
              color: FunetColorRoles.textSecondary,
              fontSize: 14,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 22),
          TextFormField(
            key: const Key('auth-login-identifier'),
            controller: _identifierController,
            focusNode: _identifierFocus,
            style: const TextStyle(
              color: FunetColorRoles.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: _fieldDecoration(
              label: 'Username, Gmail ou Numéro',
              icon: FunetSymbols.person,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Veuillez saisir un identifiant';
              }
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('auth-login-password'),
            controller: _codeController,
            focusNode: _passwordFocus,
            obscureText: _obscureCode,
            style: const TextStyle(
              color: FunetColorRoles.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _tryLogin(),
            decoration: _fieldDecoration(
              label: 'Mot de passe / Code',
              icon: FunetSymbols.lock,
              suffix: IconButton(
                onPressed: () => setState(() => _obscureCode = !_obscureCode),
                icon: Icon(
                  _obscureCode
                      ? FunetSymbols.visibilityOff
                      : FunetSymbols.visibility,
                  color: FunetColorRoles.neutralIcon,
                ),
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
          if (_lastError != null) ...[
            const SizedBox(height: 12),
            Text(
              key: const Key('auth-login-error'),
              _lastError!,
              style: const TextStyle(
                color: FunetColorRoles.destructiveAction,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            width: double.infinity,
            child: FilledButton(
              key: const Key('auth-login-submit'),
              style: FilledButton.styleFrom(
                backgroundColor: FunetColorRoles.primaryAction,
                foregroundColor: FunetColorRoles.onPrimaryAction,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FunetRadii.button),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _tryLogin,
              child: const Text(
                'Se connecter',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('auth-create-account'),
              style: OutlinedButton.styleFrom(
                foregroundColor: FunetColorRoles.textPrimary,
                side: BorderSide(
                  color:
                      FunetColorRoles.activeIndicator.withValues(alpha: 0.55),
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FunetRadii.button),
                ),
              ),
              onPressed: () {
                CreateAccountPage.open(
                  context,
                  onRegistered: () => FunetAuthSession.instance.signIn(),
                );
              },
              child: const Text(
                'Créer un compte',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    final radius = BorderRadius.circular(FunetRadii.input);
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: FunetColorRoles.textMuted),
      prefixIcon: Icon(icon, color: FunetColorRoles.neutralIcon),
      suffixIcon: suffix,
      filled: true,
      fillColor: FunetSurfaces.translucentStrong,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: FunetSurfaces.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: FunetSurfaces.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: FunetColorRoles.activeIndicator.withValues(alpha: 0.85),
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(color: FunetColorRoles.destructiveAction),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(
          color: FunetColorRoles.destructiveAction,
          width: 1.4,
        ),
      ),
    );
  }

  void _tryLogin() {
    final ok = _loginKey.currentState?.validate() ?? false;
    if (ok) {
      setState(() => _lastError = null);
      FunetAuthSession.instance.signIn();
      return;
    }
    setState(() {
      _lastError = 'Identifiant ou mot de passe invalide';
    });
  }
}

/// Logo officiel + baseline — aucune photographie.
class _AuthBrandHeader extends StatelessWidget {
  const _AuthBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          label: 'Logo FUNET',
          child: Image.asset(
            FunetBrandAssets.officialLogo,
            key: const Key('auth-official-logo'),
            height: 72,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Communication · Contenu · Fusion',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: FunetColorRoles.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

/// Présence OMNI graphique + salutation écrite (sans TTS).
class _OmniPresenceCard extends StatelessWidget {
  const _OmniPresenceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('auth-omni-presence'),
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: FunetRadius.cardBorder,
        color: FunetSurfaces.translucent,
        border: Border.all(color: FunetSurfaces.hairline),
        boxShadow: [
          BoxShadow(
            color: FunetColorRoles.activeIndicator.withValues(alpha: 0.12),
            blurRadius: 28,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color:
                      FunetColorRoles.activeIndicator.withValues(alpha: 0.35),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const OmniFaceAvatar(
              size: 56,
              active: true,
              showLabels: false,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OMNI',
                  style: TextStyle(
                    color: FunetColorRoles.activeIndicator,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kAuthOmniGreeting,
                  key: const Key('auth-omni-greeting'),
                  style: const TextStyle(
                    color: FunetColorRoles.textSecondary,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
