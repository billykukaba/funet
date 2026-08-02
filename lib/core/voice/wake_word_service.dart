/// Wake Word module — reserved for always-on "Jarvis" detection.
class WakeWordService {
  const WakeWordService();

  Future<bool> initialize() async => true;

  Future<void> startListening({required void Function() onWake}) async {}

  Future<void> stop() async {}
}
