import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';

void main() {
  test('JarvisCommandResponse parses standard backend payload', () {
    final response = JarvisCommandResponse.fromJson({
      'success': true,
      'action': JarvisActions.openChat,
      'message': 'J\'ouvre Chat.',
      'payload': {},
    });

    expect(response.success, isTrue);
    expect(response.action, JarvisActions.openChat);
    expect(response.message, 'J\'ouvre Chat.');
  });
}
