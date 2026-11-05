import 'package:funet/core/download/funet_signed_video_composer.dart';

import 'funet_signed_video_composer_resolve_stub.dart'
    if (dart.library.io) 'funet_signed_video_composer_resolve_io.dart'
    as impl;

Future<FunetSignedVideoComposer> resolveDefaultSignedVideoComposer() {
  return impl.resolvePlatformSignedVideoComposer();
}
