import 'package:funet/jarvis/context/conversation_context.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';

/// Interprets the current situation: pronouns, follow-ups, goals.
class ContextAnalyzer {
  ContextAnalyzer({MemoryManager? memoryManager})
      : _memory = memoryManager;

  MemoryManager? _memory;

  /// Late-bind memory (Core / Intelligence may attach after construction).
  void attachMemory(MemoryManager memory) {
    _memory = memory;
  }

  ResolvedUtterance analyze(
    String utterance, {
    ConversationContext? conversation,
  }) {
    final raw = utterance.trim();
    final normalized = _normalize(raw);
    final target = conversation?.previousTarget ??
        _memory?.temporaryMemory.lastTarget;
    final action = conversation?.previousAction ??
        _memory?.temporaryMemory.lastCommand;

    String? referent;
    String? goal;
    String? expanded;

    if (_isCloseFollowUp(normalized) && target != null) {
      referent = target;
      goal = 'close_$target';
      expanded = 'ferme $target';
    } else if (_isPhotoFollowUp(normalized) &&
        (target == 'profile' || action == 'OPEN_PROFILE')) {
      referent = 'profile_photo';
      goal = 'change_profile_photo';
      expanded = 'change la photo du profil';
    } else if (_isOpenChat(normalized)) {
      referent = 'chat';
      goal = 'open_chat';
    } else if (_isOpenProfile(normalized)) {
      referent = 'profile';
      goal = 'open_profile';
    } else if (_isLanguagePreference(normalized)) {
      goal = 'remember_preferred_language';
    }

    return ResolvedUtterance(
      rawText: raw,
      normalizedText: normalized,
      referent: referent,
      resolvedGoal: goal,
      expandedText: expanded,
    );
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isCloseFollowUp(String n) {
    return n == 'ferme' ||
        n == 'ferme le' ||
        n == 'ferme la' ||
        n == 'ferme ca' ||
        n == 'ferme ça' ||
        n.startsWith('ferme le') ||
        n.startsWith('ferme la') ||
        n.startsWith('ferme ca') ||
        n.startsWith('ferme ça');
  }

  bool _isPhotoFollowUp(String n) {
    return n.contains('change la photo') ||
        n.contains('changer la photo') ||
        n == 'la photo' ||
        n.contains('modifie la photo');
  }

  bool _isOpenChat(String n) {
    return n.contains('ouvrir chat') ||
        n.contains('ouvre chat') ||
        n.contains('ouvrir le chat') ||
        n.contains('ouvre le chat') ||
        n.contains('je veux ouvrir chat') ||
        n.contains('je veux ouvrir le chat');
  }

  bool _isOpenProfile(String n) {
    return n.contains('ouvre mon profil') ||
        n.contains('ouvrir mon profil') ||
        n.contains('ouvre le profil');
  }

  bool _isLanguagePreference(String n) {
    return (n.contains('retiens') ||
            n.contains('utilise toujours') ||
            n.contains('préfère') ||
            n.contains('prefere')) &&
        (n.contains('français') || n.contains('francais'));
  }
}
