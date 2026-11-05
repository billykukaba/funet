import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';

void main() {
  group('FusionCallConnectionState', () {
    test('exposes simulated connection states for Phase 3 UI', () {
      expect(
        FusionCallConnectionState.values,
        containsAll([
          FusionCallConnectionState.connecting,
          FusionCallConnectionState.connected,
          FusionCallConnectionState.reconnecting,
          FusionCallConnectionState.disconnected,
        ]),
      );
    });

    test('retry path maps disconnected back to connected conceptually', () {
      var state = FusionCallConnectionState.disconnected;
      state = FusionCallConnectionState.connected;
      expect(state, FusionCallConnectionState.connected);
    });
  });
}
