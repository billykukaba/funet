import 'package:flutter/foundation.dart';

/// Catégories de modération intelligente (pipeline futur).
enum FunetModerationCategory {
  harassment,
  spam,
  phishing,
  disinformation,
  toxic,
  other,
}

enum FunetModerationSeverity { none, low, medium, high, critical }

@immutable
class FunetModerationSignal {
  const FunetModerationSignal({
    required this.category,
    required this.severity,
    this.score = 0,
    this.rationale,
  });

  final FunetModerationCategory category;
  final FunetModerationSeverity severity;
  final double score;
  final String? rationale;
}

@immutable
class FunetModerationRequest {
  const FunetModerationRequest({
    required this.text,
    this.contentId,
    this.authorId,
    this.surface,
  });

  final String text;
  final String? contentId;
  final String? authorId;
  final String? surface;
}

@immutable
class FunetModerationReport {
  const FunetModerationReport({
    required this.signals,
    required this.safeToDisplay,
  });

  final List<FunetModerationSignal> signals;
  final bool safeToDisplay;

  FunetModerationSeverity get maxSeverity {
    var max = FunetModerationSeverity.none;
    for (final s in signals) {
      if (s.severity.index > max.index) max = s.severity;
    }
    return max;
  }
}

/// Contrat futur (ML / Azure Content Safety) — stub local non bloquant.
abstract class FunetModerationService {
  Future<FunetModerationReport> analyze(FunetModerationRequest request);
  bool get isEnforced;
}

class LocalFunetModerationService implements FunetModerationService {
  const LocalFunetModerationService();

  @override
  bool get isEnforced => false;

  @override
  Future<FunetModerationReport> analyze(FunetModerationRequest request) async {
    return const FunetModerationReport(
      signals: [],
      safeToDisplay: true,
    );
  }
}
