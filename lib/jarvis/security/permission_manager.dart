import 'package:funet/jarvis/knowledge/internal_knowledge.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// First security rules: public/internal split + sensitive action checks.
class PermissionManager {
  const PermissionManager();

  bool mayExposeToUser(JarvisIntentKind kind) {
    return kind != JarvisIntentKind.internalDenied;
  }

  /// Critical actions that will require Human-in-the-Loop when wired.
  bool requiresExplicitConfirmation(JarvisPreparedAction action) {
    // Foundation: navigation prep is not critical; future destructive actions will be.
    return false;
  }

  bool isSensitiveText(String text) {
    final n = text.toLowerCase();
    return n.contains('mot de passe') ||
        n.contains('password') ||
        n.contains('otp') ||
        n.contains('carte bancaire');
  }

  String internalDeniedMessage(InternalKnowledge internal) {
    return internal.denyPublicAccess();
  }
}
