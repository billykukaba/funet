import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';

/// Télécharge une **copie** des octets média (ne touche pas au stockage créateur).
class FunetVideoSourceFetcher {
  FunetVideoSourceFetcher({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<FunetFetchedVideoSource> fetch(String mediaUrl) async {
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

    final mime = response.headers['content-type'];
    final isVideo = FunetDownloadPolicy.looksLikeVideoUrl(mediaUrl) ||
        FunetDownloadPolicy.looksLikeVideoMime(mime) ||
        FunetDownloadPolicy.looksLikeVideoBytes(bytes);

    if (!isVideo) {
      throw const FunetDownloadNotVideoException(
        'Le média source n’est pas une vidéo (signature FUNET non applicable).',
      );
    }

    return FunetFetchedVideoSource(
      bytes: Uint8List.fromList(bytes),
      mimeType: mime?.split(';').first.trim() ?? 'video/mp4',
    );
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class FunetFetchedVideoSource {
  const FunetFetchedVideoSource({
    required this.bytes,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String mimeType;
}
