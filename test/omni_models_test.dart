import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/omni_models.dart';

void main() {
  test('OmniCommandResponse parses standard backend payload', () {
    final response = OmniCommandResponse.fromJson({
      'success': true,
      'action': OmniActions.openChat,
      'message': 'J\'ouvre Chat.',
      'payload': {},
    });

    expect(response.success, isTrue);
    expect(response.action, OmniActions.openChat);
    expect(response.message, 'J\'ouvre Chat.');
  });
}
