import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';

export 'package:funet/core/widgets/funet_follow_button.dart'
    show FunetFollowButton, FunetMessageButton;
export 'package:funet/core/widgets/funet_follow_controls.dart'
    show FunetFollowControls;

/// Alias officiel — même animation / états partout.
typedef FunetSubscribeButton = FunetFollowButton;

/// Alias officiel — S’abonner → Abonné + cloche (bouton jamais retiré).
typedef FunetSubscribeControls = FunetFollowControls;
