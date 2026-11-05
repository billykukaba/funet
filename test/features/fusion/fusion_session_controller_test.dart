import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/domain/fusion_role.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';

void main() {
  FusionSessionController build({
    List<String> names = const ['Host', 'Alex', 'Sam', 'Mia'],
    String local = 'Host',
  }) {
    return FusionSessionController(
      localDisplayName: local,
      seedParticipantNames: names,
    );
  }

  group('FusionSessionController roles', () {
    test('local seed is host by default', () {
      final s = build();
      expect(s.localRole, FusionRole.host);
      expect(s.canManageRooms, isTrue);
      expect(s.canManageStage, isTrue);
    });

    test('non-host cannot manage rooms', () {
      final s = FusionSessionController(
        localDisplayName: 'Alex',
        seedParticipantNames: const ['Host', 'Alex', 'Sam'],
        hostDisplayName: 'Host',
      );
      expect(s.localRole, FusionRole.participant);
      expect(s.canManageRooms, isFalse);
    });
  });

  group('Stage', () {
    test('add and remove from stage', () {
      final s = build();
      expect(s.addToStage('Alex'), isTrue);
      expect(s.isOnStage('Alex'), isTrue);
      expect(s.removeFromStage('Alex'), isTrue);
      expect(s.isOnStage('Alex'), isFalse);
    });

    test('set primary stage', () {
      final s = build();
      s.addToStage('Alex');
      s.addToStage('Sam');
      expect(s.setPrimaryStage('Sam'), isTrue);
      expect(s.primaryStageName(FusionRoom.mainId), 'Sam');
    });

    test('stage is independent per room', () {
      final s = build();
      final room = s.createBreakoutRoom(name: 'Design')!;
      s.moveParticipant('Alex', room.id);
      s.viewRoom(room.id);
      expect(s.addToStage('Alex'), isTrue);
      expect(s.isOnStage('Alex', roomId: room.id), isTrue);
      expect(s.isOnStage('Alex', roomId: FusionRoom.mainId), isFalse);
    });
  });

  group('Breakout rooms', () {
    test('create join leave close', () {
      final s = build();
      final a = s.createBreakoutRoom(name: 'Design', capacity: 4)!;
      final b = s.createBreakoutRoom(name: 'Marketing')!;
      expect(s.breakoutRooms.length, 2);

      expect(s.moveParticipant('Alex', a.id), isTrue);
      expect(s.moveParticipant('Sam', b.id), isTrue);
      expect(s.participantByName('Alex')!.roomId, a.id);
      expect(s.participantByName('Sam')!.roomId, b.id);

      // Un participant n'est jamais dans deux rooms.
      final roomsOfAlex = s.allParticipants
          .where((p) => p.displayName == 'Alex')
          .map((p) => p.roomId)
          .toSet();
      expect(roomsOfAlex.length, 1);

      expect(s.joinRoom(a.id), isTrue);
      expect(s.viewingRoomId, a.id);
      expect(s.leaveBreakoutToMain(), isTrue);
      expect(s.viewingRoomId, FusionRoom.mainId);
      expect(s.localParticipant!.roomId, FusionRoom.mainId);

      expect(s.closeBreakoutRoom(a.id), isTrue);
      expect(s.participantByName('Alex')!.roomId, FusionRoom.mainId);
      expect(s.breakoutRooms.any((r) => r.id == a.id), isFalse);
    });

    test('rename breakout', () {
      final s = build();
      final r = s.createBreakoutRoom(name: 'Temp')!;
      expect(s.renameBreakoutRoom(r.id, 'Design'), isTrue);
      expect(s.roomById(r.id)!.name, 'Design');
    });

    test('auto assign balances remotes', () {
      final s = build(
        names: const ['Host', 'A', 'B', 'C', 'D'],
      );
      s.createBreakoutRoom(name: 'R1');
      s.createBreakoutRoom(name: 'R2');
      expect(s.autoAssignToBreakouts(), isTrue);
      expect(s.countInRoom(FusionRoom.mainId), lessThan(5));
    });
  });

  group('Participant management', () {
    test('mute and remove', () {
      final s = build();
      expect(s.setMicMuted('Alex', true), isTrue);
      expect(s.participantByName('Alex')!.micMuted, isTrue);
      expect(s.removeFromFusion('Alex'), isTrue);
      expect(s.participantByName('Alex'), isNull);
      expect(s.allParticipants.length, 3);
    });

    test('participant counts 1 2 4 8', () {
      for (final n in [1, 2, 4, 8]) {
        final names = List.generate(n, (i) => i == 0 ? 'Host' : 'P$i');
        final s = build(names: names);
        expect(s.allParticipants.length, n);
      }
    });
  });
}
