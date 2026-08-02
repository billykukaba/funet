import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

void main() {
  test('FunetCurrentUserStore updates avatar and notifies', () {
    final store = FunetCurrentUserStore.instance;
    final originalUrl = store.profilePictureUrl;
    var ticks = 0;
    void tick() => ticks++;
    store.addListener(tick);

    final before = store.avatarEpoch;
    store.setProfilePictureUrl('https://example.com/a.png');
    expect(store.profilePictureUrl, 'https://example.com/a.png');
    expect(store.hasProfilePicture, isTrue);
    expect(store.avatarEpoch, greaterThan(before));

    store.setLocalAvatarBytes(Uint8List.fromList([1, 2, 3, 4]));
    expect(store.localAvatarBytes, isNotNull);
    expect(store.hasProfilePicture, isTrue);

    store.clearProfilePicture();
    expect(store.hasProfilePicture, isFalse);
    expect(store.localAvatarBytes, isNull);
    expect(ticks, greaterThanOrEqualTo(3));

    // Restore seed for other tests.
    store.setProfilePictureUrl(originalUrl);
    store.removeListener(tick);
  });
}
