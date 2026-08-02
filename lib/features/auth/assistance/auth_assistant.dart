/// Architecture d’assistance à la connexion — extensible, sans Azure pour l’instant.
library;

import 'dart:ui' show Locale;

/// Langues cibles (stubs prêts pour brancher Speech / Translator plus tard).
enum AuthAssistantLocale {
  fr('fr', 'Français'),
  enUs('en-US', 'English (US)'),
  ln('ln', 'Lingala'),
  sw('sw', 'Swahili'),
  lua('lua', 'Tshiluba'),
  kg('kg', 'Kikongo');

  const AuthAssistantLocale(this.code, this.label);
  final String code;
  final String label;

  static AuthAssistantLocale resolve(Locale? locale) {
    final lang = locale?.languageCode.toLowerCase() ?? 'fr';
    return switch (lang) {
      'en' => AuthAssistantLocale.enUs,
      'ln' => AuthAssistantLocale.ln,
      'sw' => AuthAssistantLocale.sw,
      'lua' || 'lu' => AuthAssistantLocale.lua,
      'kg' || 'kon' => AuthAssistantLocale.kg,
      _ => AuthAssistantLocale.fr,
    };
  }
}

/// Intentions d’aide (UI / accessibilité) — pas de logique métier auth.
enum AuthAssistantIntent {
  createAccount,
  login,
  resetPassword,
  explainStep,
  explainError,
  guideNewUser,
  readScreen,
  unknown,
}

/// Contexte UI léger pour adapter les réponses.
class AuthAssistantContext {
  const AuthAssistantContext({
    this.hasIdentifier = false,
    this.hasPassword = false,
    this.lastError,
    this.screenLabel = 'Connexion FUNET',
  });

  final bool hasIdentifier;
  final bool hasPassword;
  final String? lastError;
  final String screenLabel;
}

class AuthAssistantReply {
  const AuthAssistantReply({
    required this.intent,
    required this.message,
    this.suggestedAction,
    this.accessibilityHint,
  });

  final AuthAssistantIntent intent;
  final String message;

  /// Action UI optionnelle (ex. ouvrir Créer un compte) — gérée par l’UI.
  final String? suggestedAction;

  /// Hint pour lecteurs d’écran / TTS futur.
  final String? accessibilityHint;
}

/// Moteur local mock — prêt à être remplacé par un provider Azure/Speech.
abstract class AuthAssistantEngine {
  AuthAssistantReply respond(
    String input, {
    required AuthAssistantLocale locale,
    AuthAssistantContext context = const AuthAssistantContext(),
  });

  /// Prépare une lecture d’écran (accessibilité future).
  AuthAssistantReply describeScreen(AuthAssistantContext context);
}

/// Implémentation locale multilingue (fr / en + stubs pour LN / SW / LUA / KG).
class LocalAuthAssistantEngine implements AuthAssistantEngine {
  const LocalAuthAssistantEngine();

  @override
  AuthAssistantReply respond(
    String input, {
    required AuthAssistantLocale locale,
    AuthAssistantContext context = const AuthAssistantContext(),
  }) {
    final q = input.trim().toLowerCase();
    if (q.isEmpty) {
      return _guide(locale, context);
    }

    final intent = _detect(q);
    return switch (intent) {
      AuthAssistantIntent.createAccount => AuthAssistantReply(
          intent: intent,
          message: _msg(locale, AuthAssistantIntent.createAccount),
          suggestedAction: 'open_create_account',
          accessibilityHint: _a11y(locale, 'create'),
        ),
      AuthAssistantIntent.resetPassword => AuthAssistantReply(
          intent: intent,
          message: _msg(locale, AuthAssistantIntent.resetPassword),
          suggestedAction: 'focus_password',
          accessibilityHint: _a11y(locale, 'password'),
        ),
      AuthAssistantIntent.login => AuthAssistantReply(
          intent: intent,
          message: context.hasIdentifier && context.hasPassword
              ? _msg(locale, AuthAssistantIntent.login)
              : _msg(locale, AuthAssistantIntent.explainStep),
          suggestedAction: 'focus_login',
          accessibilityHint: _a11y(locale, 'login'),
        ),
      AuthAssistantIntent.explainError => AuthAssistantReply(
          intent: intent,
          message: context.lastError == null || context.lastError!.isEmpty
              ? _msg(locale, AuthAssistantIntent.explainError)
              : '${_msg(locale, AuthAssistantIntent.explainError)} '
                  '(${context.lastError})',
          accessibilityHint: _a11y(locale, 'error'),
        ),
      AuthAssistantIntent.readScreen => describeScreen(context),
      AuthAssistantIntent.guideNewUser ||
      AuthAssistantIntent.explainStep ||
      AuthAssistantIntent.unknown =>
        _guide(locale, context),
    };
  }

  @override
  AuthAssistantReply describeScreen(AuthAssistantContext context) {
    return AuthAssistantReply(
      intent: AuthAssistantIntent.readScreen,
      message:
          '${context.screenLabel}. Identifiant, mot de passe, connexion, créer un compte.',
      accessibilityHint: 'screen_description',
    );
  }

  AuthAssistantReply _guide(
    AuthAssistantLocale locale,
    AuthAssistantContext context,
  ) {
    return AuthAssistantReply(
      intent: AuthAssistantIntent.guideNewUser,
      message: _msg(locale, AuthAssistantIntent.guideNewUser),
      accessibilityHint: _a11y(locale, 'guide'),
    );
  }

  AuthAssistantIntent _detect(String q) {
    if (_any(q, const [
      'créer',
      'creer',
      'inscription',
      'register',
      'sign up',
      'signup',
      'compte',
    ])) {
      return AuthAssistantIntent.createAccount;
    }
    if (_any(q, const [
      'mot de passe',
      'password',
      'oublié',
      'oublie',
      'reset',
      'récupér',
      'recuper',
      'forgot',
    ])) {
      return AuthAssistantIntent.resetPassword;
    }
    if (_any(q, const [
      'erreur',
      'error',
      'incorrect',
      'invalide',
      'failed',
    ])) {
      return AuthAssistantIntent.explainError;
    }
    if (_any(q, const [
      'lire',
      'read',
      'écran',
      'ecran',
      'screen',
      'malvoyant',
    ])) {
      return AuthAssistantIntent.readScreen;
    }
    if (_any(q, const [
      'connecter',
      'connexion',
      'login',
      'sign in',
      'signin',
    ])) {
      return AuthAssistantIntent.login;
    }
    if (_any(q, const [
      'aide',
      'help',
      'comment',
      'how',
      'guide',
      'début',
      'debut',
    ])) {
      return AuthAssistantIntent.guideNewUser;
    }
    return AuthAssistantIntent.unknown;
  }

  bool _any(String q, List<String> keys) => keys.any(q.contains);

  String _msg(AuthAssistantLocale locale, AuthAssistantIntent intent) {
    // EN pour en-US ; FR pour les autres (stubs LN/SW/LUA/KG → FR pour l’instant).
    final en = locale == AuthAssistantLocale.enUs;
    return switch (intent) {
      AuthAssistantIntent.createAccount => en
          ? 'Tap “Create account” below the login button to register.'
          : 'Appuyez sur « Créer un compte » sous le bouton de connexion pour vous inscrire.',
      AuthAssistantIntent.login => en
          ? 'Enter your username, email or phone, then your password, and tap Sign in.'
          : 'Saisissez votre identifiant (username, e-mail ou numéro), puis votre mot de passe, et appuyez sur Se connecter.',
      AuthAssistantIntent.resetPassword => en
          ? 'Password recovery will be available soon. For now, try your access code or create a new account.'
          : 'La récupération de mot de passe arrivera bientôt. Pour l’instant, essayez votre code d’accès ou créez un nouveau compte.',
      AuthAssistantIntent.explainStep => en
          ? 'Fill both fields, then tap Sign in. Need an account? Use Create account.'
          : 'Remplissez les deux champs, puis appuyez sur Se connecter. Pas encore de compte ? Utilisez Créer un compte.',
      AuthAssistantIntent.explainError => en
          ? 'Check your identifier and password (at least 5 characters), then try again.'
          : 'Vérifiez votre identifiant et votre mot de passe (au moins 5 caractères), puis réessayez.',
      AuthAssistantIntent.guideNewUser => en
          ? 'Welcome to FUNET. I can help you sign in, create an account, or recover access. Ask me anytime.'
          : 'Bienvenue sur FUNET. Je peux vous aider à vous connecter, créer un compte ou récupérer l’accès. Demandez-moi à tout moment.',
      AuthAssistantIntent.readScreen => en
          ? 'Login screen: identifier, password, Sign in, Create account.'
          : 'Écran de connexion : identifiant, mot de passe, Se connecter, Créer un compte.',
      AuthAssistantIntent.unknown => en
          ? 'I can help with login, signup, or password tips. What do you need?'
          : 'Je peux aider pour la connexion, l’inscription ou le mot de passe. De quoi avez-vous besoin ?',
    };
  }

  String _a11y(AuthAssistantLocale locale, String key) =>
      'auth_assistant_$key';
}

/// Hook accessibilité — prêt pour TTS / VoiceOver sans brancher les moteurs.
abstract final class AuthAssistantAccessibility {
  static const canReadAloud = true; // flag architecture
  static const canGuideVisuallyImpaired = true;
  static const canExplainScreens = true;

  /// Point d’extension futur (Azure Speech / platform TTS).
  static Future<void> speakLater(String text) async {
    // No-op volontaire — architecture seule.
  }
}
