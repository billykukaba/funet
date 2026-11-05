import 'package:funet/features/sounds/funet_sound.dart';

/// Dernier son explicitement choisi pour une session de création.
///
/// Chaque écran de création a son [sessionId]. Effacer ou publier une
/// session ne retire pas le son d’une autre. Revenir en arrière ne
/// l’efface pas : seul un retrait ou une publication aboutie le fait.
abstract final class FunetSoundDraft {
  static FunetSound? _selected;
  static String? _sessionId;

  static FunetSound? get selected => _selected;
  static String? get sessionId => _sessionId;

  static void select(FunetSound sound, {required String sessionId}) {
    _selected = sound;
    _sessionId = sessionId;
  }

  static void clear({String? sessionId}) {
    if (sessionId != null && _sessionId != sessionId) return;
    _selected = null;
    _sessionId = null;
  }
}
