/// URLs vidéo de démonstration (mocks picsum → flux MP4 réels).
abstract final class FunetVideoUrls {
  static const samples = <String>[
    'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
  ];

  /// Si [url] n’est pas une vraie vidéo, mappe vers un sample stable via [seed].
  static String resolve(String? url, {String seed = 'funet'}) {
    final raw = (url ?? '').trim();
    final lower = raw.toLowerCase();
    if (raw.isNotEmpty &&
        (lower.contains('.mp4') ||
            lower.contains('.m3u8') ||
            lower.contains('.webm') ||
            lower.contains('.mov'))) {
      return raw;
    }
    final index = seed.hashCode.abs() % samples.length;
    return samples[index];
  }
}
