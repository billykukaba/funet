import 'package:flutter/foundation.dart';

/// Langues cibles pour la traduction intelligente (extensible).
enum FunetTranslateLocale {
  fr('fr'),
  enUs('en-US'),
  ln('ln'),
  sw('sw'),
  lua('lua'),
  kg('kg');

  const FunetTranslateLocale(this.code);
  final String code;
}

enum FunetTranslatableSurface {
  publication,
  comment,
  message,
  fusionCaption,
  liveChat,
}

@immutable
class FunetTranslationRequest {
  const FunetTranslationRequest({
    required this.surface,
    required this.sourceText,
    required this.target,
    this.sourceLocale,
    this.contentId,
  });

  final FunetTranslatableSurface surface;
  final String sourceText;
  final FunetTranslateLocale target;
  final FunetTranslateLocale? sourceLocale;
  final String? contentId;
}

@immutable
class FunetTranslationResult {
  const FunetTranslationResult({
    required this.translatedText,
    required this.target,
    this.detectedSource,
    this.providerId = 'local_stub',
  });

  final String translatedText;
  final FunetTranslateLocale target;
  final FunetTranslateLocale? detectedSource;
  final String providerId;
}

/// Contrat futur (Azure Translator / on-device) — stub local.
abstract class FunetTranslationService {
  Future<FunetTranslationResult> translate(FunetTranslationRequest request);
  bool get isReady;
}

class LocalFunetTranslationService implements FunetTranslationService {
  const LocalFunetTranslationService();

  @override
  bool get isReady => false; // architecture seule — pas de moteur actif

  @override
  Future<FunetTranslationResult> translate(FunetTranslationRequest request) async {
    // Stub : renvoie le texte source (aucune transformation métier).
    return FunetTranslationResult(
      translatedText: request.sourceText,
      target: request.target,
      detectedSource: request.sourceLocale,
    );
  }
}
