import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/domain/fusion_activity.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/domain/fusion_stage_content.dart';

void main() {
  FusionSessionController host() => FusionSessionController(
        localDisplayName: 'Host',
        seedParticipantNames: const ['Host', 'Alex', 'Sam'],
      );

  group('Sharing', () {
    test('share and stop screen', () {
      final s = host();
      expect(
        s.shareContent(
          type: FusionStageContentType.screen,
          title: 'Écran',
          subtitle: 'Fenêtre',
        ),
        isTrue,
      );
      expect(s.viewingSharedContent?.type, FusionStageContentType.screen);
      expect(s.stageModeInView(), FusionStageContentType.screen);
      expect(s.stopSharing(), isTrue);
      expect(s.viewingSharedContent, isNull);
      expect(s.stageModeInView(), FusionStageContentType.participant);
    });

    test('share photo video file', () {
      final s = host();
      expect(s.shareContent(type: FusionStageContentType.photo), isTrue);
      expect(s.shareContent(type: FusionStageContentType.video), isTrue);
      expect(s.shareContent(type: FusionStageContentType.document), isTrue);
      expect(s.viewingSharedContent?.type, FusionStageContentType.document);
    });
  });

  group('Watch / Listen', () {
    test('watch play pause stop', () {
      final s = host();
      final a = s.createWatchTogether(title: 'Demo');
      expect(a, isNotNull);
      expect(s.viewingActivity?.type, FusionActivityType.watch);
      expect(s.setMediaPlayState(FusionMediaPlayState.playing), isTrue);
      expect(s.viewingActivity!.media!.playState, FusionMediaPlayState.playing);
      expect(s.setMediaPlayState(FusionMediaPlayState.paused), isTrue);
      expect(s.setMediaPlayState(FusionMediaPlayState.stopped), isTrue);
      expect(s.viewingActivity!.media!.progressSeconds, 0);
      expect(s.stopActivity(), isTrue);
      expect(s.viewingActivity, isNull);
    });

    test('listen together', () {
      final s = host();
      expect(s.createListenTogether(), isNotNull);
      expect(s.viewingActivity?.type, FusionActivityType.listen);
    });
  });

  group('Poll / Quiz', () {
    test('poll create vote close', () {
      final s = host();
      expect(
        s.createPoll(
          question: 'Préférence ?',
          options: const ['A', 'B'],
        ),
        isNotNull,
      );
      final opt = s.viewingActivity!.poll!.options.first;
      expect(s.votePoll(opt.id), isTrue);
      expect(opt.votes, 1);
      expect(s.closePoll(), isTrue);
      expect(s.viewingActivity!.poll!.closed, isTrue);
    });

    test('quiz answer reveal', () {
      final s = host();
      expect(
        s.createQuiz(
          question: '2+2 ?',
          options: const ['3', '4', '5'],
          correctIndex: 1,
        ),
        isNotNull,
      );
      expect(s.answerQuiz(1), isTrue);
      expect(s.revealQuiz(), isTrue);
      expect(s.viewingActivity!.quiz!.revealed, isTrue);
      expect(s.viewingActivity!.quiz!.answers['Host'], 1);
    });
  });

  group('Collaboration + rooms isolation', () {
    test('notes tasks document', () {
      final s = host();
      expect(s.openCollaboration(FusionActivityType.notes), isNotNull);
      expect(s.updateNotes(body: 'Hello'), isTrue);
      expect(s.viewingActivity!.notes!.body, 'Hello');
      s.stopActivity();
      expect(s.openCollaboration(FusionActivityType.tasks), isNotNull);
      expect(s.createTask('Ship Phase 5'), isTrue);
      final id = s.viewingActivity!.tasks!.items.first.id;
      expect(s.setTaskStatus(id, FusionTaskStatus.done), isTrue);
      s.stopActivity();
      expect(s.openCollaboration(FusionActivityType.document), isNotNull);
    });

    test('activity in breakout does not affect main', () {
      final s = host();
      final room = s.createBreakoutRoom(name: 'Design')!;
      s.moveParticipant('Alex', room.id);
      s.viewRoom(room.id);
      expect(s.createWatchTogether(title: 'Breakout film'), isNotNull);
      expect(s.viewingActivity?.title, 'Breakout film');
      expect(s.mainRoom.activity, isNull);
      s.viewRoom(FusionRoom.mainId);
      expect(s.viewingActivity, isNull);
      expect(s.roomById(room.id)!.activity?.title, 'Breakout film');
    });
  });
}
