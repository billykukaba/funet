/// Compatibility aliases — old Funet* names → host-agnostic jarvis_sdk types.
///
/// Prefer [HostNavigationBridge] / [HostCommandId] in new code.
library;

import 'package:jarvis_sdk/jarvis_sdk.dart';

typedef FunetNavigationBridge = HostNavigationBridge;
typedef FunetActionResult = HostActionResult;
typedef FunetActions = HostActions;
typedef FunetCommandId = HostCommandId;
typedef FunetCommand = HostCommand;
typedef RecordingFunetNavigationBridge = RecordingHostNavigationBridge;
typedef NoopFunetNavigationBridge = NoopHostNavigationBridge;
