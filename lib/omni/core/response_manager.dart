import 'package:funet/omni/identity/omni_identity.dart';
import 'package:funet/omni/models/omni_models.dart';

/// Formats and finalizes user-facing messages from Omni Core.
class ResponseManager {
  ResponseManager({OmniIdentity? identity})
      : identity = identity ?? OmniIdentity.instance;

  final OmniIdentity identity;

  String greeting() => identity.greeting();

  String unknown() => identity.unknownHelp();

  String wrapPublic(String body) => identity.speak(body);

  OmniCoreResponse build({
    required String message,
    required OmniIntent intent,
    OmniActionPlan actionPlan = const OmniActionPlan(
      action: OmniPreparedAction.none,
    ),
    bool isPublicSafe = true,
  }) {
    return OmniCoreResponse(
      message: wrapPublic(message),
      intent: intent,
      actionPlan: actionPlan,
      isPublicSafe: isPublicSafe,
    );
  }
}
