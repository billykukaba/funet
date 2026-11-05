import 'package:funet/core/omni/funet_call_link.dart';
import 'package:funet/core/omni/omni_api_client.dart';

/// Windows, Android and iOS have no media peer in this build.
///
/// The browser implementation uses RTCPeerConnection. This file does not
/// invent a connected call when that peer is absent.
class UnavailableFunetCallLink implements FunetCallLink {
  UnavailableFunetCallLink(this.client);

  final OmniApiClient client;

  @override
  bool get available => false;

  @override
  Future<FunetCallLinkStatus> open({
    required String userId,
    required String sessionId,
  }) async {
    return const FunetCallLinkStatus(
      available: false,
      connected: false,
      state: 'unavailable',
      detail: 'Transport média absent sur cette plateforme.',
    );
  }

  @override
  Future<void> close() async {}
}

FunetCallLink createFunetCallLink(OmniApiClient client) => UnavailableFunetCallLink(client);
