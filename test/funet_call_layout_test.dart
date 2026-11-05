import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/call/funet_call_layout.dart';

void main() {
  group('FunetCallParticipantLimits', () {
    test('vidéo mobile ≤ 7', () {
      expect(
        FunetCallParticipantLimits.resolve(isVideo: true, width: 390),
        7,
      );
    });

    test('vidéo PC ≤ 15', () {
      expect(
        FunetCallParticipantLimits.resolve(isVideo: true, width: 1100),
        15,
      );
    });

    test('audio ≤ 15 même sur mobile', () {
      expect(
        FunetCallParticipantLimits.resolve(isVideo: false, width: 390),
        15,
      );
      expect(
        FunetCallParticipantLimits.resolve(isVideo: false, width: 1200),
        15,
      );
    });
  });

  group('FunetCallLayout — vidéo mobile', () {
    test('1 participant → speakerTopGrid', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 1,
        width: 390,
        height: 700,
        isVideo: true,
      );
      expect(layout.mode, FunetCallLayoutMode.speakerTopGrid);
    });

    test('2 participants → pipFocus', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 2,
        width: 390,
        height: 700,
        isVideo: true,
      );
      expect(layout.mode, FunetCallLayoutMode.pipFocus);
    });

    test('4 participants → speakerTopGrid 3 cols', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 4,
        width: 390,
        height: 700,
        isVideo: true,
      );
      expect(layout.mode, FunetCallLayoutMode.speakerTopGrid);
      expect(layout.cols, 3);
      expect(layout.rows, 1);
    });

    test('7 participants → speakerTopGrid 2×3 secondaires', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 7,
        width: 390,
        height: 700,
        isVideo: true,
      );
      expect(layout.mode, FunetCallLayoutMode.speakerTopGrid);
      expect(layout.cols, 3);
      expect(layout.rows, 2);
      expect(FunetCallLayout.secondaryGridCols(6), 3);
    });

    test('secondaires — pas de cases vides inventées', () {
      expect(FunetCallLayout.secondaryGridCols(1), 1);
      expect(FunetCallLayout.secondaryGridCols(2), 2);
      expect(FunetCallLayout.secondaryGridCols(5), 3);
    });
  });

  group('FunetCallLayout — audio', () {
    test('1 / 7 / 15 → audioGrid', () {
      for (final n in [1, 7, 15]) {
        final layout = FunetCallLayout.resolve(
          participantCount: n,
          width: 390,
          height: 700,
          isVideo: false,
        );
        expect(layout.mode, FunetCallLayoutMode.audioGrid);
        expect(layout.cols * layout.rows, greaterThanOrEqualTo(n));
      }
    });
  });

  group('FunetCallLayout — vidéo PC', () {
    test('disposition speakerSideRail adaptative', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 10,
        width: 1100,
        height: 800,
        isVideo: true,
      );
      expect(layout.mode, FunetCallLayoutMode.speakerSideRail);
    });

    test('breakpoint desktop 700', () {
      final mobile = FunetCallLayout.resolve(
        participantCount: 5,
        width: 699,
        height: 800,
        isVideo: true,
      );
      final desktop = FunetCallLayout.resolve(
        participantCount: 5,
        width: 700,
        height: 800,
        isVideo: true,
      );
      expect(mobile.mode, FunetCallLayoutMode.speakerTopGrid);
      expect(desktop.mode, FunetCallLayoutMode.speakerSideRail);
    });
  });
}
