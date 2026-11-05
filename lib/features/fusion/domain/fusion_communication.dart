import 'package:funet/core/vision/funet_translation_vision.dart';

/// États UI Live Captions (simulés — pas de STT réel).
enum FusionCaptionServiceState {
  off,
  starting,
  active,
  paused,
  error,
  reconnecting,
}

/// États UI traduction (simulés — pas de moteur de traduction).
enum FusionTranslationServiceState {
  off,
  starting,
  translating,
  paused,
  error,
  reconnecting,
}

enum FusionCaptionDisplayMode {
  original,
  translated,
  both,
}

/// Présence UI OMNI dans Fusion (pas un nouveau moteur vocal).
enum FusionOmniPresenceState {
  inactive,
  available,
  listening,
  analyzing,
  responding,
  unavailable,
}

enum FusionContextEventType {
  speaker,
  question,
  task,
  date,
  decision,
  topic,
  important,
}

/// Langues de compréhension Fusion — alignées sur [FunetTranslateLocale] + options UI.
class FusionLanguageOption {
  const FusionLanguageOption(this.code, this.label);

  final String code;
  final String label;

  static const List<FusionLanguageOption> supported = [
    FusionLanguageOption('fr', 'Français'),
    FusionLanguageOption('en-US', 'English'),
    FusionLanguageOption('es', 'Español'),
    FusionLanguageOption('pt', 'Português'),
    FusionLanguageOption('ar', 'العربية'),
    FusionLanguageOption('zh', '中文'),
    FusionLanguageOption('sw', 'Kiswahili'),
    FusionLanguageOption('ln', 'Lingala'),
  ];

  static FusionLanguageOption byCode(String code) {
    for (final o in supported) {
      if (o.code == code) return o;
    }
    return supported.first;
  }

  /// Mapping vers le contrat traduction FUNET existant quand possible.
  FunetTranslateLocale? get asFunetLocale {
    switch (code) {
      case 'fr':
        return FunetTranslateLocale.fr;
      case 'en-US':
        return FunetTranslateLocale.enUs;
      case 'sw':
        return FunetTranslateLocale.sw;
      case 'ln':
        return FunetTranslateLocale.ln;
      case 'lua':
        return FunetTranslateLocale.lua;
      case 'kg':
        return FunetTranslateLocale.kg;
      default:
        return null;
    }
  }
}

class FusionCaptionLine {
  FusionCaptionLine({
    required this.id,
    required this.roomId,
    required this.speaker,
    required this.originalText,
    required this.detectedLanguage,
    required this.at,
    this.translatedText,
  });

  final String id;
  final String roomId;
  final String speaker;
  final String originalText;
  final String detectedLanguage;
  final DateTime at;
  String? translatedText;
}

class FusionContextEvent {
  FusionContextEvent({
    required this.id,
    required this.roomId,
    required this.type,
    required this.title,
    required this.at,
    this.detail,
    this.speaker,
    this.dismissed = false,
  });

  final String id;
  final String roomId;
  final FusionContextEventType type;
  final String title;
  final DateTime at;
  final String? detail;
  final String? speaker;
  bool dismissed;

  String get typeLabelFr {
    switch (type) {
      case FusionContextEventType.speaker:
        return 'Locuteur';
      case FusionContextEventType.question:
        return 'Question détectée';
      case FusionContextEventType.task:
        return 'Tâche détectée';
      case FusionContextEventType.date:
        return 'Date détectée';
      case FusionContextEventType.decision:
        return 'Décision détectée';
      case FusionContextEventType.topic:
        return 'Sujet';
      case FusionContextEventType.important:
        return 'Point important';
    }
  }
}

extension FusionCaptionServiceStateLabel on FusionCaptionServiceState {
  String get labelFr {
    switch (this) {
      case FusionCaptionServiceState.off:
        return 'Désactivés';
      case FusionCaptionServiceState.starting:
        return 'Activation…';
      case FusionCaptionServiceState.active:
        return 'Actifs';
      case FusionCaptionServiceState.paused:
        return 'En pause';
      case FusionCaptionServiceState.error:
        return 'Indisponible';
      case FusionCaptionServiceState.reconnecting:
        return 'Reconnexion…';
    }
  }
}

extension FusionTranslationServiceStateLabel on FusionTranslationServiceState {
  String get labelFr {
    switch (this) {
      case FusionTranslationServiceState.off:
        return 'Désactivée';
      case FusionTranslationServiceState.starting:
        return 'Activation…';
      case FusionTranslationServiceState.translating:
        return 'Traduction active';
      case FusionTranslationServiceState.paused:
        return 'En pause';
      case FusionTranslationServiceState.error:
        return 'Indisponible';
      case FusionTranslationServiceState.reconnecting:
        return 'Reconnexion…';
    }
  }
}

extension FusionOmniPresenceStateLabel on FusionOmniPresenceState {
  String get labelFr {
    switch (this) {
      case FusionOmniPresenceState.inactive:
        return 'OMNI inactif';
      case FusionOmniPresenceState.available:
        return 'OMNI disponible';
      case FusionOmniPresenceState.listening:
        return 'OMNI écoute';
      case FusionOmniPresenceState.analyzing:
        return 'OMNI analyse';
      case FusionOmniPresenceState.responding:
        return 'OMNI répond';
      case FusionOmniPresenceState.unavailable:
        return 'OMNI indisponible';
    }
  }
}
