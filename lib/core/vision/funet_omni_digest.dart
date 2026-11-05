import 'package:flutter/foundation.dart';

/// Carte Digest OMNI — architecture uniquement (pas d’appel réseau).
@immutable
class OmniDigestItem {
  const OmniDigestItem({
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
class OmniDigestSnapshot {
  const OmniDigestSnapshot({
    required this.greeting,
    required this.summaryLine,
    required this.items,
    required this.generatedAt,
    this.enabled = false,
  });

  final String greeting;
  final String summaryLine;
  final List<OmniDigestItem> items;
  final DateTime generatedAt;

  /// false = architecture prête, carte non poussée en prod.
  final bool enabled;
}

/// Provider local — remplacé plus tard par Omni / backend.
abstract class OmniDigestProvider {
  Future<OmniDigestSnapshot> fetchDigest({String? userId});
}

class LocalOmniDigestProvider implements OmniDigestProvider {
  const LocalOmniDigestProvider();

  @override
  Future<OmniDigestSnapshot> fetchDigest({String? userId}) async {
    return OmniDigestSnapshot(
      greeting: 'Bonjour.',
      summaryLine:
          'Voici les principales informations importantes de votre réseau aujourd’hui.',
      items: const [
        OmniDigestItem(
          id: 'd1',
          title: '3 créateurs que vous suivez ont publié',
          deepLinkHint: 'open_home_feed',
        ),
        OmniDigestItem(
          id: 'd2',
          title: '1 invitation Fusion en attente',
          deepLinkHint: 'open_fusion',
        ),
        OmniDigestItem(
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
