/// Affichage relatif intelligent de dates FUNET.
abstract final class FunetRelativeTime {
  static String format(DateTime at, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final diff = n.difference(at);
    if (diff.isNegative || diff.inSeconds < 45) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    if (diff.inHours < 48) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';

    const months = [
      'janv.',
      'févr.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'déc.',
    ];
    final m = months[at.month - 1];
    if (at.year == n.year) return '${at.day} $m';
    return '${at.day} $m ${at.year}';
  }
}
