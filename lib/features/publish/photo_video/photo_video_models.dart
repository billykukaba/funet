import 'dart:typed_data';

enum PhotoVideoTransition { fade, slide, zoom, soft }

enum PhotoVideoMotion {
  none,
  zoomIn,
  zoomOut,
  panLeft,
  panRight,
  panUp,
  panDown,
  auto,
}

enum PhotoVideoAudioSource { none, device, recorded, catalog }

class PhotoVideoSlide {
  PhotoVideoSlide({
    required this.id,
    List<int>? imageBytes,
    Uint8List? bytes,
    this.networkUrl,
    this.duration = const Duration(seconds: 3),
    this.motion = PhotoVideoMotion.auto,
    this.transition = PhotoVideoTransition.soft,
  }) : imageBytes = bytes ?? imageBytes ?? const <int>[],
       bytes = bytes ??
           (imageBytes != null ? Uint8List.fromList(imageBytes) : null);

  final String id;
  final List<int> imageBytes;
  final Uint8List? bytes;
  final String? networkUrl;
  Duration duration;
  PhotoVideoMotion motion;
  PhotoVideoTransition transition;
}

class PhotoVideoTrack {
  const PhotoVideoTrack({
    required this.id,
    required this.title,
    this.artist = '',
    this.duration = const Duration(seconds: 30),
    this.source = PhotoVideoAudioSource.catalog,
    this.assetPath,
  });

  final String id;
  final String title;
  final String artist;
  final Duration duration;
  final PhotoVideoAudioSource source;
  final String? assetPath;
}

class PhotoVideoProject {
  PhotoVideoProject({
    required this.id,
    required this.slides,
    this.track,
    this.caption = '',
    this.transition = PhotoVideoTransition.soft,
    this.publishedClipId,
  });

  final String id;
  List<PhotoVideoSlide> slides;
  PhotoVideoTrack? track;
  String caption;
  PhotoVideoTransition transition;
  String? publishedClipId;

  String get coverUrl {
    for (final s in slides) {
      if (s.networkUrl != null && s.networkUrl!.isNotEmpty) {
        return s.networkUrl!;
      }
    }
    return '';
  }

  Duration get totalDuration {
    var ms = 0;
    for (final s in slides) {
      ms += s.duration.inMilliseconds;
    }
    return Duration(milliseconds: ms.clamp(2000, 60000));
  }

  PhotoVideoProject copy() => PhotoVideoProject(
        id: id,
        slides: List<PhotoVideoSlide>.from(slides),
        track: track,
        caption: caption,
        transition: transition,
        publishedClipId: publishedClipId,
      );
}
