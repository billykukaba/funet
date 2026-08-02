/// Identifiants FUNET — stockés sans @, affichés avec @.
abstract final class FunetUsername {
  static const reserved = {
    'admin',
    'funet',
    'jarvis',
    'support',
    'system',
    'novatech',
  };

  static const minLength = 3;
  static const maxLength = 24;

  /// Minuscules, lettres/chiffres/._ uniquement, sans @ ni espaces.
  static String normalizeUsername(String input) {
    var value = input.trim().toLowerCase();
    if (value.startsWith('@')) {
      value = value.substring(1);
    }
    value = value.replaceAll(RegExp(r'\s+'), '');
    value = value.replaceAll(RegExp(r'[^a-z0-9._]'), '');
    value = value.replaceAll(RegExp(r'\.+'), '.');
    value = value.replaceAll(RegExp(r'_+'), '_');
    value = value.replaceAll(RegExp(r'^[._]+'), '');
    value = value.replaceAll(RegExp(r'[._]+$'), '');
    if (value.length > maxLength) {
      value = value.substring(0, maxLength);
    }
    return value;
  }

  /// Propose un username à partir d'un nom d'affichage.
  static String generateUsername(
    String displayName, {
    bool Function(String username)? isTaken,
  }) {
    var base = normalizeUsername(displayName);
    if (base.isEmpty) base = 'user';
    if (base.length < minLength) {
      base = base.padRight(minLength, '0');
    }
    if (reserved.contains(base)) {
      base = '${base}user';
    }

    final taken = isTaken ?? isUsernameTakenMock;
    if (!taken(base) && isUsernameValid(base)) return base;

    for (var i = 2; i < 1000; i++) {
      final suffix = '$i';
      final maxBase = maxLength - suffix.length;
      final candidate =
          '${base.substring(0, mathMin(base.length, maxBase))}$suffix';
      if (!taken(candidate) && isUsernameValid(candidate)) return candidate;
    }
    return '$base${DateTime.now().millisecondsSinceEpoch % 10000}';
  }

  static int mathMin(int a, int b) => a < b ? a : b;

  /// Affichage UI : @username (sans doubler @).
  static String formatHandle(String username) {
    final normalized = normalizeUsername(username);
    if (normalized.isEmpty) return '@user';
    return '@$normalized';
  }

  static bool isUsernameValid(String username) {
    final value = normalizeUsername(username);
    if (value.length < minLength || value.length > maxLength) return false;
    if (reserved.contains(value)) return false;
    if (!RegExp(r'^[a-z0-9._]+$').hasMatch(value)) return false;
    if (value.contains('..') || value.contains('__')) return false;
    return true;
  }

  /// Vérification mock locale (prépare Firebase plus tard).
  static final Set<String> mockTakenUsernames = {
    'novapulse',
    'aikovibe',
    'lucamotion',
    'milacraft',
    'skyrift',
    'oceanrae',
    'billyk',
    'pixelnova',
    'echowave',
    'lunaarc',
    'kaizen',
    'neville',
  };

  static bool isUsernameTakenMock(String username) {
    return mockTakenUsernames.contains(normalizeUsername(username));
  }

  static bool isUsernameAvailable(String username) {
    return isUsernameValid(username) && !isUsernameTakenMock(username);
  }
}
