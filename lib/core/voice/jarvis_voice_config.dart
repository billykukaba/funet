/// Central Jarvis TTS profile — single source for voice tuning.
abstract final class JarvisVoiceConfig {
  static const String jarvisVoiceMode = 'natural_fast';

  /// Flutter TTS rate — natural assistant pace (ChatGPT-like).
  static const speechRate = 0.65;

  static const pitch = 1.02;

  static const volume = 1.0;

  static const language = 'fr-FR';

  /// Extra time beyond estimated speech duration before giving up.
  static const completionGraceMs = 8000;

  /// ~14 chars/sec at natural_fast rate (conservative).
  static const charsPerSecond = 14.0;

  static Duration speakTimeoutFor(String text) {
    final chars = text.trim().length;
    final estimatedMs = (chars / charsPerSecond * 1000).ceil();
    const minMs = 12000;
    const maxMs = 120000;
    final total = (estimatedMs + completionGraceMs).clamp(minMs, maxMs);
    return Duration(milliseconds: total);
  }
}
