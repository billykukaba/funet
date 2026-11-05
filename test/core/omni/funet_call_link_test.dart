import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/funet_call_link_factory.dart';
import 'package:funet/core/omni/omni_api_client.dart';

/// This platform check does not open a socket and does not invent a remote peer.
void main() {
  test('the native build does not report a connected WebRTC call', () async {
    final link = createFunetCallLink(const OmniApiClient());
    final status = await link.open(userId: 'ada', sessionId: 'session-a');
    expect(status.available, isFalse);
    expect(status.connected, isFalse);
    expect(status.state, 'unavailable');
    await link.close();
  });
}
