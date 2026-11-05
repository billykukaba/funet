import 'package:funet/core/messaging/message_action_service.dart';

/// Alerte destinée au volet du téléphone et à une session OMNI bornée.
class FunetPhoneAlert {
  const FunetPhoneAlert({
    required this.id,
    required this.actorName,
    required this.publicLine,
    this.privateBody,
    this.conversationId,
    this.demonstration = false,
  });

  /// Démonstration locale. Ce n’est pas un message arrivé par le réseau.
  factory FunetPhoneAlert.billyDemonstration() {
    return const FunetPhoneAlert(
      id: 'demo-billy-message',
      actorName: 'Billy',
      publicLine: 'Billy t’a envoyé un message.',
      privateBody: 'Texte de démonstration, pas un message reçu.',
      conversationId: 'demo-billy',
      demonstration: true,
    );
  }

  final String id;
  final String actorName;
  final String publicLine;
  final String? privateBody;
  final String? conversationId;
  final bool demonstration;

  /// Copie affichable dans le volet : jamais de contenu privé.
  FunetPhoneAlert get shade {
    return FunetPhoneAlert(
      id: id,
      actorName: actorName,
      publicLine: publicLine,
      conversationId: conversationId,
      demonstration: demonstration,
    );
  }
}

enum FunetOmniAlertPhase { waitingPermission, revealed, confirming, closed }

class FunetOmniAlertStep {
  const FunetOmniAlertStep({
    required this.phase,
    required this.speech,
    required this.privateVisible,
  });

  final FunetOmniAlertPhase phase;
  final String speech;
  final bool privateVisible;
}

/// Porte d’autorisation pour une seule alerte.
///
/// Reconnaît un refus, une autorisation de lecture, ou un texte dicté.
/// Ne comprend pas une question libre et ne lit rien sans accord.
class FunetOmniAlertController {
  FunetOmniAlertController({
    required this.alert,
    required this.sendReply,
  });

  static const deactivateAfter = Duration(seconds: 3);

  final FunetPhoneAlert alert;
  final Future<MessageActionResult> Function(String text) sendReply;

  bool _visible = false;

  FunetOmniAlertStep start() {
    _visible = false;
    return _step(
      FunetOmniAlertPhase.waitingPermission,
      '${alert.publicLine} Je n’ai pas lu le contenu. '
      'Tu peux m’autoriser à le lire.',
    );
  }

  Future<FunetOmniAlertStep> hear(String utterance) async {
    final folded = foldAlertUtterance(utterance);
    if (folded.isEmpty) {
      return _step(
        FunetOmniAlertPhase.waitingPermission,
        'Je n’ai rien entendu. Tu peux m’autoriser à lire, ou me dicter une réponse.',
      );
    }
    if (_isStop(folded)) {
      return _step(
        FunetOmniAlertPhase.closed,
        'D’accord. Je ne lis rien et je me désactive.',
      );
    }
    final reply = _dictatedReply(utterance);
    if (reply != null) {
      if (reply.isEmpty) {
        return _step(
          _visible
              ? FunetOmniAlertPhase.revealed
              : FunetOmniAlertPhase.waitingPermission,
          'Quel texte est-ce que j’écris ?',
        );
      }
      final result = await sendReply(reply);
      final speech = result.ok
          ? 'La réponse est préparée. J’ai écrit : $reply. '
              'Elle n’est pas livrée sur un autre téléphone.'
          : 'Je n’ai pas envoyé de réponse. ${result.message}';
      return _step(FunetOmniAlertPhase.confirming, speech);
    }
    if (_isRead(folded)) {
      final body = alert.privateBody?.trim() ?? '';
      if (body.isEmpty) {
        return _step(
          FunetOmniAlertPhase.waitingPermission,
          'Il n’y a pas de contenu à lire. Je n’ai rien ouvert.',
        );
      }
      _visible = true;
      final prefix = alert.demonstration
          ? 'Démonstration. Ce n’est pas un message reçu par le réseau. '
          : '';
      return _step(
        FunetOmniAlertPhase.revealed,
        '$prefix${alert.actorName} a écrit : $body',
      );
    }
    return _step(
      _visible
          ? FunetOmniAlertPhase.revealed
          : FunetOmniAlertPhase.waitingPermission,
      'Je n’ai pas compris. Tu peux m’autoriser à lire, ou me dicter une réponse.',
    );
  }

  FunetOmniAlertStep _step(FunetOmniAlertPhase phase, String speech) {
    return FunetOmniAlertStep(
      phase: phase,
      speech: speech,
      privateVisible: _visible,
    );
  }
}

String foldAlertUtterance(String input) {
  var value = input.toLowerCase().trim();
  const letters = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    '’': "'",
    '‘': "'",
  };
  letters.forEach((from, to) {
    value = value.replaceAll(from, to);
  });
  value = value.replaceAll(RegExp('[-_]'), ' ');
  value = value.replaceAll(RegExp('[^a-z0-9 \']'), ' ');
  return value.replaceAll(RegExp(r'\s+'), ' ').trim();
}

bool _isStop(String folded) {
  return folded == 'non' ||
      folded == 'stop' ||
      folded.startsWith('laisse') ||
      folded.contains('ne lis pas') ||
      folded.contains('desactive');
}

bool _isRead(String folded) {
  return folded.contains('dit quoi') ||
      folded == 'lis' ||
      folded.startsWith('lis ') ||
      folded == 'lire' ||
      folded.startsWith('lire ') ||
      folded.contains('autorise') ||
      folded == 'oui';
}

final _replyPattern = RegExp(
  r"^(reponds|repond|ecris)( lui| la)? (.+)$",
);

/// `null` si ce n’est pas un ordre d’écriture. Chaîne vide si l’ordre n’a pas de texte.
String? _dictatedReply(String original) {
  final folded = foldAlertUtterance(original);
  if (folded == 'reponds' ||
      folded == 'reponds lui' ||
      folded == 'repond' ||
      folded == 'repond lui' ||
      folded == 'ecris' ||
      folded == 'ecris lui') {
    return '';
  }
  final match = _replyPattern.firstMatch(folded);
  if (match == null) return null;
  final tail = match.group(3)!.trim();
  final index = original.toLowerCase().indexOf(tail);
  if (index >= 0) return original.substring(index).trim();
  return tail;
}
