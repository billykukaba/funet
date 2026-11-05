import 'package:funet/features/fusion/domain/fusion_role.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';

/// Participant de session Fusion (UI locale — pas de média réel).
class FusionSessionParticipant {
  FusionSessionParticipant({
    required this.id,
    required this.displayName,
    required this.role,
    this.roomId = FusionRoom.mainId,
    this.micMuted = false,
    this.camOff = false,
    this.isLocal = false,
  });

  final String id;
  final String displayName;
  FusionRole role;
  String roomId;
  bool micMuted;
  bool camOff;
  final bool isLocal;

  FusionSessionParticipant copy() => FusionSessionParticipant(
        id: id,
        displayName: displayName,
        role: role,
        roomId: roomId,
        micMuted: micMuted,
        camOff: camOff,
        isLocal: isLocal,
      );
}
