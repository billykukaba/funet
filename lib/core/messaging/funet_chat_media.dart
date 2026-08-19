/// Sélection / capture médias pour la messagerie classique FUNET.
library;

import 'package:file_picker/file_picker.dart';

/// Point d’entrée unique « Caméra » de la barre de saisie.
enum FunetChatMediaSource {
  /// Capture photo (caméra) — peut être simulée selon la plateforme.
  takePhoto,

  /// Enregistrement vidéo (caméra) — peut être simulé selon la plateforme.
  recordVideo,

  /// Photo depuis la galerie / fichiers.
  galleryPhoto,

  /// Vidéo depuis la galerie / fichiers.
  galleryVideo,
}

/// Fichier média prêt à être validé puis envoyé.
class FunetChatMediaFile {
  const FunetChatMediaFile({
    required this.name,
    required this.sizeBytes,
    required this.mimeType,
    required this.source,
    this.path,
    this.bytes,
    this.simulated = false,
  });

  final String name;
  final int sizeBytes;
  final String mimeType;
  final FunetChatMediaSource source;
  final String? path;
  final List<int>? bytes;
  final bool simulated;

  bool get isVideo => mimeType.startsWith('video/');
  bool get isImage => mimeType.startsWith('image/');
}

/// Service réutilisable pour ouvrir caméra / galerie (Web + Android).
///
/// Aujourd’hui : galerie via [FilePicker] ; capture caméra simulée
/// (architecture prête pour brancher un plugin natif plus tard).
class FunetChatMediaService {
  FunetChatMediaService._();
  static final FunetChatMediaService instance = FunetChatMediaService._();

  /// Sélectionne un ou plusieurs fichiers selon [source].
  /// Retourne `null` si l’utilisateur annule.
  Future<List<FunetChatMediaFile>?> pick(FunetChatMediaSource source) async {
    switch (source) {
      case FunetChatMediaSource.takePhoto:
        return _simulateCapture(
          source: source,
          namePrefix: 'photo',
          extension: 'jpg',
          mimeType: 'image/jpeg',
          approxBytes: 180 * 1024,
        );
      case FunetChatMediaSource.recordVideo:
        return _simulateCapture(
          source: source,
          namePrefix: 'video',
          extension: 'mp4',
          mimeType: 'video/mp4',
          approxBytes: 2 * 1024 * 1024,
        );
      case FunetChatMediaSource.galleryPhoto:
        return _pickFromFiles(
          source: source,
          type: FileType.image,
          allowMultiple: true,
        );
      case FunetChatMediaSource.galleryVideo:
        return _pickFromFiles(
          source: source,
          type: FileType.video,
          allowMultiple: true,
        );
    }
  }

  List<FunetChatMediaFile> _simulateCapture({
    required FunetChatMediaSource source,
    required String namePrefix,
    required String extension,
    required String mimeType,
    required int approxBytes,
  }) {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return [
      FunetChatMediaFile(
        name: '$namePrefix-$stamp.$extension',
        sizeBytes: approxBytes,
        mimeType: mimeType,
        source: source,
        simulated: true,
      ),
    ];
  }

  Future<List<FunetChatMediaFile>?> _pickFromFiles({
    required FunetChatMediaSource source,
    required FileType type,
    required bool allowMultiple,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: allowMultiple,
      type: type,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return null;

    return [
      for (final f in result.files)
        FunetChatMediaFile(
          name: f.name,
          sizeBytes: f.size,
          mimeType: _guessMime(f.name, type),
          source: source,
          path: f.path,
          bytes: f.bytes,
        ),
    ];
  }

  static String _guessMime(String name, FileType type) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return 'image/heic';
    }
    if (lower.endsWith('.mp4')) return 'video/mp4';
    if (lower.endsWith('.mov')) return 'video/quicktime';
    if (lower.endsWith('.webm')) return 'video/webm';
    if (lower.endsWith('.mkv')) return 'video/x-matroska';
    if (type == FileType.video) return 'video/mp4';
    return 'image/jpeg';
  }
}
