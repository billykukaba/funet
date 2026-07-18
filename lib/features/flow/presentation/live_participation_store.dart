/// État partagé (mock) pour les demandes de participation Live.
class LiveParticipationStore {
  LiveParticipationStore._();

  static final instance = LiveParticipationStore._();

  final Map<String, String> _pendingRequests = {};
  final Map<String, String> _authorizedParticipants = {};

  String? pendingRequestFor(String liveId) => _pendingRequests[liveId];

  String? authorizedParticipantFor(String liveId) =>
      _authorizedParticipants[liveId];

  bool hasPendingRequest(String liveId) => _pendingRequests.containsKey(liveId);

  bool isAuthorized(String liveId) =>
      _authorizedParticipants.containsKey(liveId);

  void requestParticipation(String liveId, String requesterName) {
    _pendingRequests[liveId] = requesterName;
  }

  void authorize(String liveId) {
    final name = _pendingRequests.remove(liveId);
    if (name != null) {
      _authorizedParticipants[liveId] = name;
    }
  }

  void revoke(String liveId) {
    _pendingRequests.remove(liveId);
    _authorizedParticipants.remove(liveId);
  }
}
