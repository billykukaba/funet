/// Anti-fraude / intégrité — validation côté client + intention serveur.
///
/// Les totaux likes/vues/abonnés ne doivent pas être décidés uniquement ici.
library;

import 'package:funet/core/integrity/security_log.dart';

class IntegrityActionResult {
  const IntegrityActionResult({
    required this.accepted,
    this.reason,
    this.serverAuthoritative = true,
  });

  final bool accepted;
  final String? reason;
  final bool serverAuthoritative;
}

abstract class IntegrityRepository {
  Future<IntegrityActionResult> intendLike({
    required String userId,
    required String contentId,
    required bool like,
  });

  Future<IntegrityActionResult> intendView({
    required String userId,
    required String contentId,
    required Duration visibleFor,
  });

  Future<IntegrityActionResult> intendFollow({
    required String userId,
    required String targetUserId,
  });

  Future<IntegrityActionResult> intendInvitation({
    required String senderId,
    required String receiverId,
  });

  Future<IntegrityActionResult> validateUpload({
    required String mimeType,
    required int sizeBytes,
    required String fileName,
  });
}

/// Garde-fous locaux (rate limit) — le serveur reste source de vérité.
class LocalIntegrityRepository implements IntegrityRepository {
  LocalIntegrityRepository._();
  static final LocalIntegrityRepository instance = LocalIntegrityRepository._();

  final Set<String> _activeLikes = {};
  final Map<String, DateTime> _lastFollow = {};
  final Map<String, List<DateTime>> _invitationTimes = {};
  final Map<String, DateTime> _lastView = {};
  final Map<String, List<DateTime>> _likeBurst = {};
  final Map<String, DateTime> _tempBlocks = {};

  static const _maxInvitesPerHour = 5;
  static const _followCooldown = Duration(seconds: 2);
  static const _minViewDuration = Duration(milliseconds: 800);
  static const _likeBurstWindow = Duration(seconds: 3);
  static const _maxLikesInBurst = 4;
  static const _tempBlockDuration = Duration(minutes: 2);
  static const _maxUploadBytes = 50 * 1024 * 1024;
  static const _allowedMime = {
    'image/jpeg',
    'image/png',
    'image/webp',
    'video/mp4',
    'audio/mpeg',
    'audio/mp4',
    'application/pdf',
  };

  /// Like actif pour (userId, contentId) — source locale d’état UI.
  bool isLikedBy(String userId, String contentId) =>
      _activeLikes.contains('$userId|$contentId');

  /// Identifiants de contenu likés par [userId]. Même clé que [isLikedBy].
  Set<String> likedContentIdsFor(String userId) {
    if (userId.isEmpty) return const {};
    final prefix = '$userId|';
    return {
      for (final key in _activeLikes)
        if (key.startsWith(prefix)) key.substring(prefix.length),
    };
  }

  bool _isTemporarilyBlocked(String userId) {
    final until = _tempBlocks[userId];
    if (until == null) return false;
    if (until.isBefore(DateTime.now())) {
      _tempBlocks.remove(userId);
      return false;
    }
    return true;
  }

  void _recordBurstLike(String userId) {
    final now = DateTime.now();
    final list = _likeBurst.putIfAbsent(userId, () => []);
    list.removeWhere((t) => now.difference(t) > _likeBurstWindow);
    list.add(now);
    if (list.length >= _maxLikesInBurst) {
      _tempBlocks[userId] = now.add(_tempBlockDuration);
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.rapidLikes,
          message: 'Rafale de likes — blocage temporaire',
          userId: userId,
        ),
      );
    }
  }

  @override
  Future<IntegrityActionResult> intendLike({
    required String userId,
    required String contentId,
    required bool like,
  }) async {
    if (userId.isEmpty || contentId.isEmpty) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.unauthorized,
          message: 'Like sans identifiants valides',
          userId: userId,
          contentId: contentId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Authentification requise',
      );
    }
    if (_isTemporarilyBlocked(userId)) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.rateLimited,
          message: 'Like refusé — utilisateur temporairement bloqué',
          userId: userId,
          contentId: contentId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Action temporairement limitée',
      );
    }
    final key = '$userId|$contentId';
    if (like) {
      if (_activeLikes.contains(key)) {
        return const IntegrityActionResult(
          accepted: false,
          reason: 'Like déjà actif (idempotent)',
        );
      }
      _recordBurstLike(userId);
      if (_isTemporarilyBlocked(userId)) {
        return const IntegrityActionResult(
          accepted: false,
          reason: 'Action trop rapide',
        );
      }
      _activeLikes.add(key);
    } else {
      _activeLikes.remove(key);
    }
    return const IntegrityActionResult(accepted: true);
  }

  @override
  Future<IntegrityActionResult> intendView({
    required String userId,
    required String contentId,
    required Duration visibleFor,
  }) async {
    if (userId.isEmpty || contentId.isEmpty) {
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Session non identifiable',
      );
    }
    if (visibleFor.isNegative) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.negativeCounterRejected,
          message: 'Durée de vue négative refusée',
          userId: userId,
          contentId: contentId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Valeur de vue invalide',
      );
    }
    if (visibleFor < _minViewDuration) {
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Durée de vue insuffisante',
      );
    }
    final key = '$userId|$contentId';
    final last = _lastView[key];
    if (last != null &&
        DateTime.now().difference(last) < const Duration(seconds: 30)) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.repeatedViews,
          message: 'Vue répétée trop tôt',
          userId: userId,
          contentId: contentId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Vue déjà comptée récemment (déduplication)',
      );
    }
    _lastView[key] = DateTime.now();
    return const IntegrityActionResult(accepted: true);
  }

  @override
  Future<IntegrityActionResult> intendFollow({
    required String userId,
    required String targetUserId,
  }) async {
    final key = '$userId|$targetUserId';
    final last = _lastFollow[key];
    if (last != null && DateTime.now().difference(last) < _followCooldown) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.rateLimited,
          message: 'Follow trop rapide',
          userId: userId,
          contentId: targetUserId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Action trop rapide — anti-spam',
      );
    }
    _lastFollow[key] = DateTime.now();
    return const IntegrityActionResult(accepted: true);
  }

  @override
  Future<IntegrityActionResult> intendInvitation({
    required String senderId,
    required String receiverId,
  }) async {
    final now = DateTime.now();
    final list = _invitationTimes.putIfAbsent(senderId, () => []);
    list.removeWhere((t) => now.difference(t) > const Duration(hours: 1));
    if (list.length >= _maxInvitesPerHour) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.spamSuspected,
          message: 'Limite invitations / heure',
          userId: senderId,
          contentId: receiverId,
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Limite d’invitations atteinte (anti-spam)',
      );
    }
    list.add(now);
    return const IntegrityActionResult(accepted: true);
  }

  @override
  Future<IntegrityActionResult> validateUpload({
    required String mimeType,
    required int sizeBytes,
    required String fileName,
  }) async {
    if (sizeBytes <= 0 || sizeBytes > _maxUploadBytes) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.uploadRejected,
          message: 'Taille upload invalide ($sizeBytes)',
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Taille de fichier invalide',
      );
    }
    if (!_allowedMime.contains(mimeType.toLowerCase())) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.uploadRejected,
          message: 'MIME refusé',
        ),
      );
      return IntegrityActionResult(
        accepted: false,
        reason: 'Type MIME non autorisé: $mimeType',
      );
    }
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.exe') ||
        lower.endsWith('.bat') ||
        lower.endsWith('.js') ||
        lower.endsWith('.apk')) {
      FunetSecurityLog.instance.record(
        SecurityEvent(
          kind: SecurityEventKind.uploadRejected,
          message: 'Extension dangereuse',
        ),
      );
      return const IntegrityActionResult(
        accepted: false,
        reason: 'Extension dangereuse refusée',
      );
    }
    return const IntegrityActionResult(accepted: true);
  }
}
