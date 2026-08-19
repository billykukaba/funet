import 'package:flutter/foundation.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';

/// Carte Digest JARVIS — affichage hôte ; intelligence dans JARVIS Core.
@immutable
class JarvisDigestItem {
  const JarvisDigestItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.deepLinkHint,
  });

  final String id;
  final String title;
  final String? subtitle;

  /// Hint de navigation future (ex. open_alerts, open_chat:userId).
  final String? deepLinkHint;
}

@immutable
class JarvisDigestSnapshot {
  const JarvisDigestSnapshot({
    required this.greeting,
    required this.summaryLine,
    required this.items,
    required this.generatedAt,
    this.enabled = false,
  });

  final String greeting;
  final String summaryLine;
  final List<JarvisDigestItem> items;
  final DateTime generatedAt;

  /// false = architecture prête, carte non poussée en prod.
  final bool enabled;
}

/// Provider local — remplacé plus tard par Jarvis / backend.
abstract class JarvisDigestProvider {
  Future<JarvisDigestSnapshot> fetchDigest({String? userId});
}

class LocalJarvisDigestProvider implements JarvisDigestProvider {
  const LocalJarvisDigestProvider();

  @override
  Future<JarvisDigestSnapshot> fetchDigest({String? userId}) async {
    return JarvisDigestSnapshot(
      greeting: 'Bonjour.',
      summaryLine:
          'Voici les principales informations importantes de votre réseau aujourd’hui.',
      items: const [
        JarvisDigestItem(
          id: 'd1',
          title: '3 créateurs que vous suivez ont publié',
          deepLinkHint: 'open_home_feed',
        ),
        JarvisDigestItem(
          id: 'd2',
          title: '1 invitation Fusion en attente',
          deepLinkHint: 'open_fusion',
        ),
        JarvisDigestItem(
          id: 'd3',
          title: '2 messages non lus',
          deepLinkHint: 'open_chat',
        ),
      ],
      generatedAt: DateTime.now(),
      enabled: true,
    );
  }
}

/// Digest branché sur Social Intelligence Suite (Core) — signaux publics uniquement.
class CoreSocialDigestProvider implements JarvisDigestProvider {
  CoreSocialDigestProvider({JarvisClient? client})
      : _client = client ?? JarvisClient();

  final JarvisClient _client;

  @override
  Future<JarvisDigestSnapshot> fetchDigest({String? userId}) async {
    final uid = (userId == null || userId.isEmpty) ? 'funet_guest' : userId;
    final reco = await _client.socialRecommend(
      userId: uid,
      surface: 'home',
      interests: const ['funet', 'tech'],
      recentTopics: const ['Flow', '#FUNET'],
      publicSignals: const [
        {'kind': 'topic', 'label': '#FUNET', 'score': 0.9},
        {'kind': 'content', 'label': 'Flow court', 'score': 0.8},
      ],
    );
    if (!reco.success || reco.items.isEmpty) {
      return const LocalJarvisDigestProvider().fetchDigest(userId: userId);
    }
    final items = reco.items.take(3).map((raw) {
      final id = raw['id']?.toString() ?? 's';
      final title = raw['label']?.toString() ?? 'Suggestion';
      final reason = raw['reason']?.toString();
      return JarvisDigestItem(
        id: id,
        title: title,
        subtitle: reason,
        deepLinkHint: 'open_home_feed',
      );
    }).toList();
    return JarvisDigestSnapshot(
      greeting: 'Bonjour.',
      summaryLine: reco.message.isNotEmpty
          ? reco.message
          : 'Suggestions sociales personnalisées (signaux publics).',
      items: items,
      generatedAt: DateTime.now(),
      enabled: true,
    );
  }
}
