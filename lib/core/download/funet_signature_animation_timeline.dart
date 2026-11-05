import 'package:funet/core/branding/funet_official_signature.dart';

/// Timeline d’animation pour le brûlage vidéo (dessin puis maintien).
abstract final class FunetSignatureAnimationTimeline {
  FunetSignatureAnimationTimeline._();

  /// Aligné sur [FunetOfficialSignatureState.duration].
  static const Duration drawDuration = FunetOfficialSignatureState.duration;

  /// Progression globale 0→1 de l’animation de dessin à l’instant [elapsed].
  ///
  /// Après [drawDuration], retourne toujours `1` (signature stable).
  static double drawProgressAt(Duration elapsed) {
    if (elapsed <= Duration.zero) return 0;
    if (elapsed >= drawDuration) return 1;
    return elapsed.inMicroseconds / drawDuration.inMicroseconds;
  }

  /// Nombre de frames de dessin à [fps] (sans le maintien).
  static int drawFrameCount({required int fps}) {
    final safeFps = fps.clamp(12, 60);
    return ((drawDuration.inMilliseconds / 1000) * safeFps).ceil().clamp(1, 180);
  }

  /// Instant de la frame d’index [frameIndex] pendant le dessin.
  static Duration elapsedForDrawFrame(int frameIndex, {required int fps}) {
    final safeFps = fps.clamp(12, 60);
    final t = frameIndex / safeFps;
    return Duration(microseconds: (t * 1000000).round());
  }
}
