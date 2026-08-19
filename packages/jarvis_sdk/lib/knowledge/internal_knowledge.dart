import 'package:jarvis_sdk/knowledge/public_knowledge.dart';

/// Gate for internal documentation — never exposed to end users.
class InternalKnowledge {
  /// Public-safe refusal when a user asks for internal material.
  String denyPublicAccess() => PublicKnowledge().refusalInternal;

  /// Whether [topic] looks like an internal-only topic id.
  bool isInternalTopic(String topic) {
    const internal = {
      'architecture',
      'agents',
      'tome_5',
      'azure_internal',
      'action_engine_internals',
      'bible_interne',
    };
    return internal.contains(topic.toLowerCase());
  }

  /// Internal modules may call this later; public path must use [denyPublicAccess].
  Never revealInternal() {
    throw UnsupportedError(
      'Internal Jarvis documentation must not be returned to end users.',
    );
  }
}
