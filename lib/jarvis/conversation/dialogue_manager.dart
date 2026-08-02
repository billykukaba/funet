import 'package:funet/jarvis/conversation/conversation_state.dart';

/// Resolved dialogue turn (references + coherence).
class DialogueTurn {
  const DialogueTurn({
    required this.rawText,
    required this.normalizedText,
    this.expandedText,
    this.isCorrection = false,
    this.isFollowUp = false,
    this.isStop = false,
    this.resolvedEntity,
    this.resolvedAction,
  });

  final String rawText;
  final String normalizedText;

  /// Utterance with pronouns filled when possible.
  final String? expandedText;
  final bool isCorrection;
  final bool isFollowUp;
  final bool isStop;
  final String? resolvedEntity;
  final String? resolvedAction;
}

/// Manages turn-taking, references (« lui », corrections), coherence.
class DialogueManager {
  DialogueTurn interpret(String utterance, ConversationState state) {
    final raw = utterance.trim();
    final n = _normalize(raw);

    if (_isStop(n)) {
      return DialogueTurn(
        rawText: raw,
        normalizedText: n,
        isStop: true,
        resolvedAction: 'stop_speech',
      );
    }

    if (_isCorrection(n)) {
      final target = _correctionTarget(n);
      return DialogueTurn(
        rawText: raw,
        normalizedText: n,
        expandedText: target == 'chat' ? 'ouvre chat' : 'ouvre $target',
        isCorrection: true,
        resolvedAction: 'open_$target',
      );
    }

    if (_isFindFriend(n)) {
      return DialogueTurn(
        rawText: raw,
        normalizedText: n,
        expandedText: raw,
        resolvedEntity: 'ami',
        resolvedAction: 'find_friend',
      );
    }

    if (_isSendMessageFollowUp(n) && state.lastEntity != null) {
      return DialogueTurn(
        rawText: raw,
        normalizedText: n,
        expandedText: 'envoie un message à ${state.lastEntity}',
        isFollowUp: true,
        resolvedEntity: state.lastEntity,
        resolvedAction: 'send_message',
      );
    }

    if (_isSendMessageFollowUp(n) && state.lastEntityKind == 'friend') {
      return DialogueTurn(
        rawText: raw,
        normalizedText: n,
        expandedText: 'envoie un message à ami',
        isFollowUp: true,
        resolvedEntity: 'ami',
        resolvedAction: 'send_message',
      );
    }

    return DialogueTurn(
      rawText: raw,
      normalizedText: n,
      expandedText: raw,
    );
  }

  void updateStateAfterTurn(DialogueTurn turn, ConversationState state) {
    if (turn.isStop) return;

    if (turn.resolvedAction == 'find_friend') {
      state.topic = 'retrouver un ami';
      state.currentGoal = 'find_friend';
      state.lastEntity = turn.resolvedEntity ?? 'ami';
      state.lastEntityKind = 'friend';
      state.lastAction = 'find_friend';
      return;
    }

    if (turn.resolvedAction == 'send_message') {
      state.currentGoal = 'send_message';
      state.lastAction = 'send_message';
      if (turn.resolvedEntity != null) {
        state.lastEntity = turn.resolvedEntity;
      }
      return;
    }

    if (turn.isCorrection) {
      state.lastAction = turn.resolvedAction;
      state.currentGoal = turn.resolvedAction;
      if (turn.resolvedAction?.contains('chat') == true) {
        state.topic = 'navigation_chat';
      }
      return;
    }

    if (turn.resolvedAction != null) {
      state.lastAction = turn.resolvedAction;
    }
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isStop(String n) {
    return n == 'stop' ||
        n == 'arrête' ||
        n == 'arrete' ||
        n == 'tais toi' ||
        n == 'silence' ||
        n.startsWith('stop ') ||
        n.startsWith('arrête') ||
        n.startsWith('arrete');
  }

  bool _isCorrection(String n) {
    return n.startsWith('non') ||
        n.contains('ouvre plutôt') ||
        n.contains('ouvre plutot') ||
        n.contains('je voulais') ||
        n.contains('plutôt') ||
        n.contains('plutot');
  }

  String _correctionTarget(String n) {
    if (n.contains('chat') || n.contains('message')) return 'chat';
    if (n.contains('flow')) return 'flow';
    if (n.contains('home') || n.contains('accueil')) return 'home';
    if (n.contains('profil')) return 'profile';
    return 'chat';
  }

  bool _isFindFriend(String n) {
    return n.contains('trouve mon ami') ||
        n.contains('trouver mon ami') ||
        n.contains('cherche mon ami') ||
        n.contains('retrouve mon ami');
  }

  bool _isSendMessageFollowUp(String n) {
    return n.contains('envoie lui') ||
        n.contains('envoie-lui') ||
        n.contains('envoie lui un message') ||
        n.contains('envoie-lui un message') ||
        n.contains('envoie un message') ||
        n.contains('écris lui') ||
        n.contains('ecris lui');
  }
}
