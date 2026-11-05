import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_media_kind.dart';

/// Télécharge une **copie** des octets média et classifie image / vidéo.
///
/// Ne se fie pas uniquement à l’extension : magic bytes → MIME → URL.
class FunetMediaSourceFetcher {
  FunetMediaSourceFetcher({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<FunetFetchedMediaSource> fetch(String mediaUrl) async {
    final uri = Uri.tryParse(mediaUrl);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      throw const FunetDownloadFetchException(
        'URL média invalide pour le téléchargement.',
      );
    }

    late final http.Response response;
    try {
      response = await _client.get(uri);
    } catch (e) {
      throw FunetDownloadFetchException('Échec réseau: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FunetDownloadFetchException(
        'Téléchargement source HTTP ${response.statusCode}.',
      );
    }

    final bytes = response.bodyBytes;
    if (bytes.isEmpty) {
      throw const FunetDownloadFetchException('Fichier média vide.');
    }

    final mimeHeader = response.headers['content-type'];
    final mime = mimeHeader?.split(';').first.trim();
    final kind = FunetDownloadPolicy.classifyFetchedMedia(
      bytes: bytes,
      mimeType: mime,
      mediaUrl: mediaUrl,
    );

    final resolvedMime = mime ??
        switch (kind) {
          FunetMediaKind.image => 'image/png',
          FunetMediaKind.video => 'video/mp4',
          FunetMediaKind.unknown => 'application/octet-stream',
        };

    return FunetFetchedMediaSource(
      bytes: Uint8List.fromList(bytes),
      mimeType: resolvedMime,
      kind: kind,
      sourceUrl: mediaUrl,
    );
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class FunetFetchedMediaSource {
  const FunetFetchedMediaSource({
    required this.bytes,
    required this.mimeType,
    required this.kind,
    required this.sourceUrl,
  });

  final Uint8List bytes;
  final String mimeType;
  final FunetMediaKind kind;
  final String sourceUrl;
}
