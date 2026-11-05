/// Direct device call. A stored signal is not a connected media call.
class FunetCallLinkStatus {
  const FunetCallLinkStatus({
    required this.available,
    required this.connected,
    required this.state,
    this.detail = '',
  });

  final bool available;
  final bool connected;
  final String state;
  final String detail;
}

abstract class FunetCallLink {
  bool get available;

  Future<FunetCallLinkStatus> open({
    required String userId,
    required String sessionId,
  });

  Future<void> close();
}
