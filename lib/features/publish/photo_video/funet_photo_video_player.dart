import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:funet/features/publish/photo_video/photo_video_models.dart';

/// Lecteur Photo→Vidéo simplifié (slides images, mock timeline).
class FunetPhotoVideoPlayer extends StatefulWidget {
  const FunetPhotoVideoPlayer({
    super.key,
    required this.project,
    this.fit = BoxFit.cover,
    this.autoplay = false,
    this.showControls = false,
  });

  final PhotoVideoProject project;
  final BoxFit fit;
  final bool autoplay;
  final bool showControls;

  @override
  State<FunetPhotoVideoPlayer> createState() => FunetPhotoVideoPlayerState();
}

class FunetPhotoVideoPlayerState extends State<FunetPhotoVideoPlayer> {
  var _index = 0;
  var _playing = false;

  void play() {
    if (_playing) return;
    setState(() => _playing = true);
  }

  void pause() {
    if (!_playing) return;
    setState(() => _playing = false);
  }

  void toggle() => _playing ? pause() : play();

  @override
  void initState() {
    super.initState();
    if (widget.autoplay) _playing = true;
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.project.slides;
    if (slides.isEmpty) {
      return const ColoredBox(color: Color(0xFF141820));
    }
    final slide = slides[_index.clamp(0, slides.length - 1)];
    final bytes = Uint8List.fromList(slide.imageBytes);
    return GestureDetector(
      onTap: toggle,
      child: bytes.isEmpty
          ? const ColoredBox(color: Color(0xFF1A1F28))
          : Image.memory(bytes, fit: widget.fit, gaplessPlayback: true),
    );
  }
}
