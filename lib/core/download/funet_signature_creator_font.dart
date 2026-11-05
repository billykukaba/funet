import 'dart:io' show File, Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Police pour le nom créateur dans les exports signés (hors UI Flutter).
///
/// Sous `flutter_test`, la police par défaut est **Ahem** (chaque glyphe =
/// un rectangle) — d’où des « blocs » illisibles dans les PNG de validation.
/// On charge donc une police système réelle quand c’est possible, sans
/// nouvelle dépendance pubspec.
abstract final class FunetSignatureCreatorFont {
  FunetSignatureCreatorFont._();

  static const family = 'FunetSignatureCreator';

  static bool _loaded = false;
  static bool _loadAttempted = false;
  static String? _resolvedPath;

  static bool get isLoaded => _loaded;
  static String? get resolvedPath => _resolvedPath;

  /// Idempotent — à appeler avant tout [TextPainter] d’export signé.
  static Future<void> ensureLoaded() async {
    if (_loaded || _loadAttempted) return;
    _loadAttempted = true;

    if (kIsWeb) {
      // Navigateur : polices système via le moteur — pas Ahem.
      _loaded = true;
      return;
    }

    final path = _firstExistingPath(_candidatePaths());
    if (path == null) {
      // Android / iOS / desktop sans fichier trouvé : famille plateforme.
      _loaded = true;
      return;
    }

    try {
      final bytes = await File(path).readAsBytes();
      if (bytes.isEmpty) {
        _loaded = true;
        return;
      }
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
      _resolvedPath = path;
      _loaded = true;
    } catch (_) {
      // Fallback silencieux vers la police plateforme.
      _loaded = true;
    }
  }

  /// Remet l’état (tests).
  @visibleForTesting
  static void debugReset() {
    _loaded = false;
    _loadAttempted = false;
    _resolvedPath = null;
  }

  static String? _firstExistingPath(List<String> paths) {
    for (final p in paths) {
      try {
        if (File(p).existsSync()) return p;
      } catch (_) {}
    }
    return null;
  }

  static List<String> _candidatePaths() {
    if (kIsWeb) return const [];
    try {
      if (Platform.isWindows) {
        final windir = Platform.environment['WINDIR'] ?? r'C:\Windows';
        return [
          '$windir\\Fonts\\segoeui.ttf',
          '$windir\\Fonts\\arial.ttf',
          '$windir\\Fonts\\calibri.ttf',
        ];
      }
      if (Platform.isMacOS) {
        return const [
          '/System/Library/Fonts/SFNS.ttf',
          '/System/Library/Fonts/Helvetica.ttc',
          '/Library/Fonts/Arial.ttf',
        ];
      }
      if (Platform.isLinux) {
        return const [
          '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
          '/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf',
          '/usr/share/fonts/truetype/freefont/FreeSans.ttf',
        ];
      }
    } catch (_) {}
    return const [];
  }
}
