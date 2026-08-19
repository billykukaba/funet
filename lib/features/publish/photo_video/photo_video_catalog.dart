import 'package:funet/features/publish/photo_video/photo_video_models.dart';

/// Catalogue musique mock pour l’éditeur Photo→Vidéo.
abstract final class PhotoVideoMusicCatalog {
  static const tracks = <PhotoVideoTrack>[
    PhotoVideoTrack(id: 'm1', title: 'Neon Pulse', artist: 'FUNET'),
    PhotoVideoTrack(id: 'm2', title: 'Soft Wave', artist: 'FUNET'),
    PhotoVideoTrack(id: 'm3', title: 'City Night', artist: 'FUNET'),
  ];

  static List<PhotoVideoTrack> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return tracks;
    return tracks
        .where(
          (t) =>
              t.title.toLowerCase().contains(q) ||
              t.artist.toLowerCase().contains(q),
        )
        .toList();
  }

  static void syncSlidesToTrack(
    List<PhotoVideoSlide> slides,
    PhotoVideoTrack track,
  ) {
    if (slides.isEmpty) return;
    final each = track.duration.inMilliseconds ~/ slides.length;
    for (final s in slides) {
      s.duration = Duration(milliseconds: each.clamp(800, 8000));
    }
  }

  static void syncSlidesToRhythm(
    List<PhotoVideoSlide> slides, [
    PhotoVideoTrack? track,
  ]) {
    if (track != null) {
      syncSlidesToTrack(slides, track);
      return;
    }
    for (final s in slides) {
      s.duration = const Duration(milliseconds: 2200);
    }
  }
}
