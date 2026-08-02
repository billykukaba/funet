import 'package:funet/jarvis/identity/jarvis_identity.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Formats and finalizes user-facing messages from Jarvis Core.
class ResponseManager {
  ResponseManager({JarvisIdentity? identity})
      : identity = identity ?? JarvisIdentity.instance;

  final JarvisIdentity identity;

  String greeting() => identity.greeting();

  String unknown() => identity.unknownHelp();

  String wrapPublic(String body) => identity.speak(body);

  JarvisCoreResponse build({
    required String message,
    required JarvisIntent intent,
    JarvisActionPlan actionPlan = const JarvisActionPlan(
      action: JarvisPreparedAction.none,
    ),
    bool isPublicSafe = true,
  }) {
    return JarvisCoreResponse(
      message: wrapPublic(message),
      intent: intent,
      actionPlan: actionPlan,
      isPublicSafe: isPublicSafe,
    );
  }
}
