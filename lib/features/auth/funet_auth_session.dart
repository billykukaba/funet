import 'package:flutter/foundation.dart';

/// Session d’authentification FUNET (UI) — source partagée AuthGate ↔ Paramètres.
///
/// Ne stocke aucune donnée utilisateur. Une déconnexion ferme uniquement
/// la session locale ; le profil / contenus restent intacts.
class FunetAuthSession extends ChangeNotifier {
  FunetAuthSession._();
  static final FunetAuthSession instance = FunetAuthSession._();

  bool _authenticated = false;

  bool get isAuthenticated => _authenticated;

  void signIn() {
    if (_authenticated) return;
    _authenticated = true;
    notifyListeners();
  }

  /// Ferme la session sur cet appareil. N’efface pas le profil ni les données.
  void signOut() {
    if (!_authenticated) return;
    _authenticated = false;
    notifyListeners();
  }
}
