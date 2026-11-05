import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Lecteur de préécoute. Une seule instance active à la fois.
abstract class FunetSoundPreviewPlayer {
  Future<void> play(String source);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> dispose();
  void listenComplete(void Function() onComplete);
}

/// Arrête la préécoute précédente quand une autre commence,
/// et libère le lecteur quand l’écran propriétaire se ferme.
abstract final class FunetSoundPreviewHub {
  static FunetSoundPreviewPlayer Function() factory =
      FunetAudioplayersPreview.new;

  static FunetSoundPreviewPlayer? _player;
  static String? _owner;

  static Future<void> play(String ownerId, String source) async {
    if (_owner != null && _owner != ownerId) {
      await _player?.stop();
    }
    _player ??= factory();
    _owner = ownerId;
    await _player!.play(source);
  }

  static Future<void> pause(String ownerId) async {
    if (_owner != ownerId) return;
    await _player?.pause();
  }

  static Future<void> resume(String ownerId) async {
    if (_owner != ownerId) return;
    await _player?.resume();
  }

  static void listenComplete(String ownerId, void Function() onComplete) {
    if (_owner != ownerId) return;
    _player?.listenComplete(onComplete);
  }

  static Future<void> release(String ownerId) async {
    if (_owner != ownerId) return;
    final player = _player;
    _player = null;
    _owner = null;
    await player?.stop();
    await player?.dispose();
  }

  static Future<void> resetForTests() async {
    final player = _player;
    _player = null;
    _owner = null;
    factory = FunetAudioplayersPreview.new;
    await player?.dispose();
  }
}

/// Lecture réelle via `audioplayers` (Web, Android, bureau).
///
/// Aucun fichier audio n’est fourni par les mocks. Cette classe ne joue
/// que la source passée : URL http(s), asset `asset:` ou chemin local.
class FunetAudioplayersPreview implements FunetSoundPreviewPlayer {
  FunetAudioplayersPreview() : _player = AudioPlayer();

  final AudioPlayer _player;
  StreamSubscription<void>? _completeSub;
  void Function()? _onComplete;

  @override
  Future<void> play(String source) async {
    await _player.stop();
    await _player.play(_source(source));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() => _player.stop();

  @override
  void listenComplete(void Function() onComplete) {
    _onComplete = onComplete;
    _completeSub ??= _player.onPlayerComplete.listen((_) {
      _onComplete?.call();
    });
  }

  @override
  Future<void> dispose() async {
    await _completeSub?.cancel();
    _completeSub = null;
    _onComplete = null;
    await _player.dispose();
  }

  Source _source(String raw) {
    final source = raw.trim();
    if (source.startsWith('asset:')) {
      return AssetSource(source.substring('asset:'.length));
    }
    final uri = Uri.tryParse(source);
    if (uri != null && (uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https'))) {
      return UrlSource(source);
    }
    return DeviceFileSource(source);
  }
}
