import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/call/funet_call_layout.dart';

void main() {
  group('FunetCallLayout', () {
    test('1 distant → PIP focus', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 2,
        width: 390,
        height: 700,
      );
      expect(layout.mode, FunetCallLayoutMode.pipFocus);
    });

    test('3 participants → 2 + 1', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 3,
        width: 800,
        height: 600,
      );
      expect(layout.mode, FunetCallLayoutMode.gridTwoPlusOne);
      expect(layout.cols, 2);
      expect(layout.rows, 2);
    });

    test('4 participants → 2×2', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 4,
        width: 800,
        height: 600,
      );
      expect(layout.mode, FunetCallLayoutMode.grid);
      expect(layout.cols, 2);
      expect(layout.rows, 2);
    });

    test('6 participants → grille intelligente', () {
      final layout = FunetCallLayout.resolve(
        participantCount: 6,
        width: 1000,
        height: 700,
      );
      expect(layout.mode, FunetCallLayoutMode.grid);
      expect(layout.cols * layout.rows, greaterThanOrEqualTo(6));
      expect(layout.cols * layout.rows - 6, lessThan(layout.cols));
    });
  });
}
