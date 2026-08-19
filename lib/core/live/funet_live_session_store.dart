import 'package:flutter/foundation.dart';
import 'package:funet/core/live/funet_live_models.dart';
import 'package:funet/core/models/post_models.dart';

/// Store local des Lives (mock) — cycle LIVE → PUBLISHED.
///
/// Pas de second cerveau : publication Home = [Publication] dérivée.
class FunetLiveSessionStore extends ChangeNotifier {
  FunetLiveSessionStore._();
  static final instance = FunetLiveSessionStore._();

  final Map<String, FunetLiveSession> _sessions = {};
  final List<Publication> _publishedFromLive = [];

  /// Lives terminés publiés comme Long Video (sans coins bleus).
  List<Publication> get publishedFromLive =>
      List.unmodifiable(_publishedFromLive);

  FunetLiveSession? session(String id) => _sessions[id];

  FunetLiveSession ensureFromStream({
    required String id,
    required String title,
    required String authorName,
    required String authorAvatar,
    required String mediaUrl,
    required DateTime startedAt,
    int viewerCount = 0,
  }) {
    final existing = _sessions[id];
    if (existing != null) return existing;
    final session = FunetLiveSession(
      id: id,
      title: title,
      authorName: authorName,
      authorAvatar: authorAvatar,
      mediaUrl: mediaUrl,
      status: FunetLiveStatus.live,
      startedAt: startedAt,
      viewerCount: viewerCount,
    );
    _sessions[id] = session;
    return session;
  }

  /// Spectateur : horloge « live edge » (secondes depuis le début).
  double liveEdgeSeconds(String id) {
    final s = _sessions[id];
    if (s == null) return 0;
    return s.elapsed.inMilliseconds / 1000.0;
  }

  Future<Publication?> endLiveAsHost(String id) async {
    final current = _sessions[id];
    if (current == null || !current.isLive) return null;

    _sessions[id] = current.copyWith(status: FunetLiveStatus.ending);
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 400));
    _sessions[id] = _sessions[id]!.copyWith(
      status: FunetLiveStatus.processing,
      endedAt: DateTime.now(),
    );
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 700));

    final done = _sessions[id]!;
    final pubId = 'live-vod-${done.id}';
    final publication = Publication(
      id: pubId,
      authorName: done.authorName,
      authorAvatar: done.authorAvatar,
      type: PublicationType.longVideo,
      caption: done.title,
      mediaUrl: done.mediaUrl,
      likes: 0,
      comments: 0,
      shares: 0,
      views: done.viewerCount,
      fromEndedLive: true,
      liveEndedAt: done.endedAt,
      sourceLiveId: done.id,
    );

    _sessions[id] = done.copyWith(
      status: FunetLiveStatus.published,
      publishedPublicationId: pubId,
    );
    _publishedFromLive.insert(0, publication);
    notifyListeners();
    return publication;
  }

  bool deletePublishedLive(String publicationId) {
    final before = _publishedFromLive.length;
    _publishedFromLive.removeWhere((p) => p.id == publicationId);
    for (final e in _sessions.entries.toList()) {
      if (e.value.publishedPublicationId == publicationId) {
        _sessions[e.key] = e.value.copyWith(status: FunetLiveStatus.deleted);
      }
    }
    if (_publishedFromLive.length != before) {
      notifyListeners();
      return true;
    }
    return false;
  }
}
