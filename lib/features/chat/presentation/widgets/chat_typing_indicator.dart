import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_typing_dots.dart';

enum ChatActivityKind { typing, recordingVoice, sendingPhoto, preparingFile }

class ChatActivityParticipant {
  const ChatActivityParticipant({
    required this.displayName,
    this.kind = ChatActivityKind.typing,
  });

  final String displayName;
  final ChatActivityKind kind;
}

/// Indicateur « ami écrit… » / vocal / photo / groupe.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({
    super.key,
    required this.participants,
  });

  final List<ChatActivityParticipant> participants;

  String get label {
    if (participants.isEmpty) return '';
    if (participants.length == 1) {
      final p = participants.first;
      final name = p.displayName;
      return switch (p.kind) {
        ChatActivityKind.typing => '$name écrit…',
        ChatActivityKind.recordingVoice => '$name enregistre un message vocal…',
        ChatActivityKind.sendingPhoto => '$name envoie une photo…',
        ChatActivityKind.preparingFile => '$name prépare un fichier…',
      };
    }
    if (participants.length == 2) {
      return '${participants[0].displayName} et ${participants[1].displayName} écrivent…';
    }
    return '${participants.length} personnes écrivent…';
  }

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return const SizedBox.shrink();
    final voice = participants.length == 1 &&
        participants.first.kind == ChatActivityKind.recordingVoice;

    return Semantics(
      liveRegion: true,
      label: label,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Row(
          children: [
            if (voice)
              const FunetIcon(
                FunetSymbols.mic,
                size: 14,
                color: FunetColorRoles.neutralIcon,
              )
            else
              const FunetTypingDots(size: 5),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  color: FunetColorRoles.tertiaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Contrôle local/mock : affiche puis efface l’activité après inactivité.
class ChatTypingController extends ChangeNotifier {
  ChatTypingController({this.hideAfter = const Duration(seconds: 4)});

  final Duration hideAfter;
  final List<ChatActivityParticipant> _participants = [];
  Timer? _timer;

  List<ChatActivityParticipant> get participants =>
      List.unmodifiable(_participants);

  void setParticipants(List<ChatActivityParticipant> next) {
    _participants
      ..clear()
      ..addAll(next);
    notifyListeners();
    _restartHideTimer();
  }

  void clear() {
    _timer?.cancel();
    _participants.clear();
    notifyListeners();
  }

  void _restartHideTimer() {
    _timer?.cancel();
    if (_participants.isEmpty) return;
    _timer = Timer(hideAfter, clear);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
