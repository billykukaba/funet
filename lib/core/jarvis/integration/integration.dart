/// FUNET ↔ JARVIS permanent integration layer.
///
/// ```text
/// FUNET UI / Voice
///     → FunetJarvisRuntime
///         → jarvis_sdk (JarvisCore)
///             → HostNavigationBridge
///                 → FunetHostNavigationBridge
///                     → FUNET navigation
/// ```
library;

export 'funet_host_navigation_bridge.dart';
export 'funet_jarvis_compat.dart';
