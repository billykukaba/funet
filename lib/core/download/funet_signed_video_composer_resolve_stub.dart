import 'package:funet/core/download/funet_signed_video_composer.dart';

Future<FunetSignedVideoComposer> resolvePlatformSignedVideoComposer() async {
  return const FunetUnavailableSignedVideoComposer();
}
