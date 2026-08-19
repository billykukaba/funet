/// Live smoke: FUNET JarvisClient → JARVIS Core (requires Core on :8001).
///
/// Run with Core up:
///   flutter test test/jarvis/etape45_live_client_test.dart
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:http/http.dart' as http;

void main() {
  final client = JarvisClient(baseUrl: 'http://127.0.0.1:8001');

  setUpAll(() async {
    try {
      final res = await http
          .get(Uri.parse('http://127.0.0.1:8001/health'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode != 200) {
        fail('JARVIS Core health HTTP ${res.statusCode}');
      }
    } catch (e) {
      fail(
        'JARVIS Core must be running on :8001 before Étape 4–5 live client tests ($e)',
      );
    }
  });

  test('ping reports Core online', () async {
    final online = await client.ping();
    expect(online, isTrue);
  });

  test('sendCommand Ouvre Chat → OPEN_CHAT with message', () async {
    final sw = Stopwatch()..start();
    final res = await client.sendCommand(
      userId: 'etape45_funet',
      text: 'Ouvre Chat',
      source: 'funet_voice',
    );
    sw.stop();
    expect(res.action, JarvisActions.openChat);
    expect(res.message.trim(), isNotEmpty);
    expect(sw.elapsedMilliseconds, lessThan(5000));
  });

  test('sendTurn unknown phrase still returns a message', () async {
    final res = await client.sendTurn(
      userId: 'etape45_funet',
      text: 'xyzabc nonsense',
      context: const {},
      source: 'funet_voice',
    );
    expect(res.message.trim(), isNotEmpty);
    expect(
      res.action == JarvisActions.unknown ||
          res.action == JarvisActions.clarify ||
          res.action.isNotEmpty,
      isTrue,
    );
  });

  test('network error message is user-facing (not silent)', () async {
    final dead = JarvisClient(baseUrl: 'http://127.0.0.1:59999');
    final res = await dead.sendCommand(
      userId: 'etape45_funet',
      text: 'Ouvre Home',
    );
    expect(res.success, isFalse);
    expect(res.message.contains('problème') || res.message.contains('Jarvis'), isTrue);
  });
}
