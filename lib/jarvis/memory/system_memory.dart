import 'package:funet/jarvis/knowledge/internal_knowledge.dart';
import 'package:funet/jarvis/knowledge/public_knowledge.dart';

/// Internal system facts — FUNET / JARVIS public rules only.
/// Never stores private user data.
class SystemMemory {
  SystemMemory({
    PublicKnowledge? publicKnowledge,
    InternalKnowledge? internalKnowledge,
  })  : _public = publicKnowledge ?? PublicKnowledge(),
        _internal = internalKnowledge ?? InternalKnowledge();

  final PublicKnowledge _public;
  final InternalKnowledge _internal;

  final Map<String, String> _rules = {
    'assistant_name': 'JARVIS',
    'platform_name': 'FUNET',
    'default_locale': 'fr',
    'privacy_policy': 'tome_0',
  };

  Map<String, String> get rules => Map.unmodifiable(_rules);

  String? rule(String key) => _rules[key];

  /// Public FAQ / knowledge only.
  String? publicFact(String faqKey) => _public.answerFaq(faqKey);

  String aboutJarvis() => _public.aboutJarvisShort();

  /// Internal topics are never readable through system memory for end users.
  String? tryReadTopic(String topic) {
    if (_internal.isInternalTopic(topic)) {
      return null;
    }
    return _rules[topic] ?? _public.answerFaq(topic);
  }

  String denyInternal() => _internal.denyPublicAccess();
}
