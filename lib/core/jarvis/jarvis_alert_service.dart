import 'dart:async';

import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Announces only important FUNET alerts — throttled, non-intrusive.
class JarvisAlertService {
  JarvisAlertService._();

  static final JarvisAlertService instance = JarvisAlertService._();

  final Set<String> _announcedIds = {};
  DateTime? _lastAnnouncementAt;
  Timer? _timer;
  bool _running = false;

  static const _minInterval = Duration(minutes: 2);

  void start() {
    if (_running) return;
    _running = true;

    // Never announce at cold start — bootstrap calls this after UI delay.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      unawaited(_checkAlerts());
    });
  }

  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _checkAlerts({bool initial = false}) async {
    try {
      final voiceState = BackgroundVoiceService.instance.voiceState;
      if (voiceState.isJarvisListening ||
          voiceState.isJarvisProcessing ||
          voiceState.isJarvisSpeaking) return;

      final now = DateTime.now();
      if (!initial &&
          _lastAnnouncementAt != null &&
          now.difference(_lastAnnouncementAt!) < _minInterval) {
        return;
      }

      for (final note in HomeMockData.notifications) {
        if (!note.jarvisImportant) continue;
        if (_announcedIds.contains(note.stableId)) continue;

        final message = _announcementFor(note);
        if (message == null) continue;

        _announcedIds.add(note.stableId);
        _lastAnnouncementAt = now;
        VoicePipelineLog.jarvisTtsStart();
        await BackgroundVoiceService.instance.textToSpeech.speakAndWait(
          message,
        );
        VoicePipelineLog.jarvisTtsEnd();
        break;
      }
    } catch (error) {
      VoicePipelineLog.jarvisError(error);
    }
  }

  String? _announcementFor(FunetNotification note) {
    final user = MockData.currentUser.username;
    switch (note.category) {
      case AlertCategory.messages:
        final actor = note.actorUsername ?? 'quelqu\'un';
        return '$user, $actor vient de t\'envoyer un message.';
      case AlertCategory.discovertEvents:
        if (note.title.contains('Invitation')) {
          final actor = note.actorUsername ?? 'un créateur';
          return '$user, tu as une nouvelle invitation Fusion de $actor.';
        }
        return '$user, événement FUNET important : ${note.body}';
      case AlertCategory.liveAnnouncements:
        return '$user, un live important vient de commencer : ${note.body}';
      case AlertCategory.mentions:
        if (note.title.toLowerCase().contains('sécurité') ||
            note.title.toLowerCase().contains('securite')) {
          return '$user, alerte sécurité : ${note.body}';
        }
        return null;
      default:
        return null;
    }
  }
}
