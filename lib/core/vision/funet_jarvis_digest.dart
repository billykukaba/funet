import 'package:flutter/foundation.dart';

/// Carte Digest JARVIS — architecture uniquement (pas d’appel réseau).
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
