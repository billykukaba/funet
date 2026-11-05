import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Apparence officielle FUNET.
enum FunetAppearanceMode {
  light,
  dark,
}

extension FunetAppearanceModeX on FunetAppearanceMode {
  String get storageValue => switch (this) {
        FunetAppearanceMode.light => 'light',
        FunetAppearanceMode.dark => 'dark',
      };

  ThemeMode get themeMode => switch (this) {
        FunetAppearanceMode.light => ThemeMode.light,
        FunetAppearanceMode.dark => ThemeMode.dark,
      };

  FunetPalette get palette => switch (this) {
        FunetAppearanceMode.light => FunetPalette.light,
        FunetAppearanceMode.dark => FunetPalette.midnight,
      };

  static FunetAppearanceMode? tryParse(String? raw) {
    switch (raw) {
      case 'light':
        return FunetAppearanceMode.light;
      case 'dark':
        return FunetAppearanceMode.dark;
      default:
        return null;
    }
  }
}

/// Stockage local de l’apparence — indépendant de la session auth.
abstract class FunetAppearanceStorage {
  Future<FunetAppearanceMode?> read();

  Future<void> write(FunetAppearanceMode mode);
}

/// Persistance in-memory (tests).
class FunetMemoryAppearanceStorage implements FunetAppearanceStorage {
  FunetAppearanceMode? value;

  @override
  Future<FunetAppearanceMode?> read() async => value;

  @override
  Future<void> write(FunetAppearanceMode mode) async {
    value = mode;
  }
}

/// Persistance appareil (Web, Android, desktop) — clé non liée au compte.
class FunetSharedPreferencesAppearanceStorage
    implements FunetAppearanceStorage {
  /// Clé device-level. Ne jamais la supprimer lors d’une déconnexion.
  static const storageKey = 'funet.appearance.mode';

  @override
  Future<FunetAppearanceMode?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return FunetAppearanceModeX.tryParse(prefs.getString(storageKey));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(FunetAppearanceMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, mode.storageValue);
    } catch (_) {
      // La préférence reste en mémoire ; l’écriture pourra réussir plus tard.
    }
  }
}

/// Contrôleur d’apparence global FUNET.
///
/// Défaut : Light Luxury tant qu’aucune préférence n’existe.
/// Ne doit jamais être réinitialisé par une déconnexion.
class FunetAppearance extends ChangeNotifier {
  FunetAppearance({FunetAppearanceStorage? storage})
      : _storage = storage ?? FunetSharedPreferencesAppearanceStorage();

  static FunetAppearance instance = FunetAppearance();

  final FunetAppearanceStorage _storage;

  /// LIGHT LUXURY tant qu’hydrate() n’a pas trouvé de préférence.
  FunetAppearanceMode _mode = FunetAppearanceMode.light;
  var _hydrated = false;
  Future<void>? _hydrateFuture;

  FunetAppearanceMode get mode => _mode;
  bool get isDark => _mode == FunetAppearanceMode.dark;
  bool get isLight => _mode == FunetAppearanceMode.light;
  bool get isHydrated => _hydrated;
  ThemeMode get themeMode => _mode.themeMode;
  FunetPalette get palette => _mode.palette;

  static FunetAppearance of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<FunetAppearanceScope>();
    return scope?.notifier ?? instance;
  }

  /// Lit la préférence locale. Absence → Light Luxury.
  Future<void> hydrate() {
    return _hydrateFuture ??= _hydrate();
  }

  Future<void> _hydrate() async {
    if (_hydrated) return;
    final stored = await _storage.read();
    if (stored != null && stored != _mode) {
      _mode = stored;
      notifyListeners();
    }
    _hydrated = true;
  }

  Future<void> setMode(FunetAppearanceMode mode) async {
    if (_mode != mode) {
      _mode = mode;
      notifyListeners();
    }
    await _storage.write(mode);
  }

  Future<void> setDark(bool dark) {
    return setMode(
      dark ? FunetAppearanceMode.dark : FunetAppearanceMode.light,
    );
  }

  /// La déconnexion ne doit jamais appeler ceci.
  /// Exposé uniquement pour les tests d’isolation.
  @visibleForTesting
  static void debugReset({FunetAppearanceStorage? storage}) {
    instance = FunetAppearance(storage: storage ?? FunetMemoryAppearanceStorage());
  }
}

/// Propage [FunetAppearance] sans recréer le navigator.
class FunetAppearanceScope extends InheritedNotifier<FunetAppearance> {
  const FunetAppearanceScope({
    super.key,
    required FunetAppearance appearance,
    required super.child,
  }) : super(notifier: appearance);
}

/// Marque tout le sous-arbre à reconstruire lors d’un changement d’apparence
/// tout en préservant les [State] (scroll, formulaires, session).
class FunetAppearanceRebuilder extends StatefulWidget {
  const FunetAppearanceRebuilder({
    super.key,
    required this.mode,
    required this.child,
  });

  final FunetAppearanceMode mode;
  final Widget child;

  @override
  State<FunetAppearanceRebuilder> createState() =>
      _FunetAppearanceRebuilderState();
}

class _FunetAppearanceRebuilderState extends State<FunetAppearanceRebuilder> {
  @override
  void didUpdateWidget(covariant FunetAppearanceRebuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode == widget.mode) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _dirtySubtree(context as Element);
    });
  }

  void _dirtySubtree(Element element) {
    element.visitChildren((child) {
      child.markNeedsBuild();
      _dirtySubtree(child);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
