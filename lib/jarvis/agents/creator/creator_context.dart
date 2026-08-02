import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/context/context_manager.dart';
import 'package:funet/jarvis/memory/memory_manager.dart';

/// Creative intent inside Creator Engine (sub-routing).
enum CreatorIntent {
  suggestIdea,
  improveText,
  analyzeContent,
  adviseCreator,
  genericCreate,
}

/// Content / publication situation for creative help.
class CreatorSituation {
  const CreatorSituation({
    this.contentType = 'publication',
    this.creatorGoal,
    this.publishSurface = 'home',
    this.locale = 'fr',
    this.preferredTone,
    this.draftExcerpt,
  });

  /// publication | flow | fusion | description | text
  final String contentType;
  final String? creatorGoal;
  final String publishSurface;
  final String locale;
  final String? preferredTone;
  final String? draftExcerpt;

  CreatorSituation copyWith({
    String? contentType,
    String? creatorGoal,
    String? publishSurface,
    String? locale,
    String? preferredTone,
    String? draftExcerpt,
  }) {
    return CreatorSituation(
      contentType: contentType ?? this.contentType,
      creatorGoal: creatorGoal ?? this.creatorGoal,
      publishSurface: publishSurface ?? this.publishSurface,
      locale: locale ?? this.locale,
      preferredTone: preferredTone ?? this.preferredTone,
      draftExcerpt: draftExcerpt ?? this.draftExcerpt,
    );
  }
}

/// Builds creative situation from Context Manager + authorized Memory.
class CreatorContext {
  CreatorContext({
    ContextManager? contextManager,
    MemoryManager? memoryManager,
  })  : _contextManager = contextManager,
        _memoryManager = memoryManager;

  final ContextManager? _contextManager;
  final MemoryManager? _memoryManager;

  CreatorSituation build(
    AgentRequest request, {
    required CreatorIntent intent,
  }) {
    final conversation = request.contextManager?.conversation ??
        _contextManager?.conversation;
    final screen = conversation?.screenId ??
        request.contextManager?.current.screenId;

    final surface = _surfaceFromScreen(screen);
    final contentType = _contentTypeFor(intent, request.text, surface);
    final goal = _goalFor(intent);

    String? tone;
    if (request.allowUserMemory) {
      final memory = request.memoryManager ?? _memoryManager;
      tone = memory?.userMemory.get('preferred_tone') ??
          memory?.userMemory.preferredLanguage;
    }

    return CreatorSituation(
      contentType: contentType,
      creatorGoal: goal,
      publishSurface: surface,
      locale: conversation?.locale ?? 'fr',
      preferredTone: tone,
      draftExcerpt: _extractQuotedOrTrailing(request.text),
    );
  }

  String _surfaceFromScreen(String? screenId) {
    final s = (screenId ?? '').toLowerCase();
    if (s.contains('flow')) return 'flow';
    if (s.contains('fusion')) return 'fusion';
    if (s.contains('publish') || s.contains('composer')) return 'publish';
    return 'home';
  }

  String _contentTypeFor(
    CreatorIntent intent,
    String text,
    String surface,
  ) {
    final n = text.toLowerCase();
    if (n.contains('description')) return 'description';
    if (n.contains('flow') || surface == 'flow') return 'flow';
    if (n.contains('fusion') || surface == 'fusion') return 'fusion';
    if (n.contains('vidéo') || n.contains('video')) return 'flow';
    if (intent == CreatorIntent.analyzeContent) return 'publication';
    return 'publication';
  }

  String _goalFor(CreatorIntent intent) {
    switch (intent) {
      case CreatorIntent.suggestIdea:
        return 'ideate';
      case CreatorIntent.improveText:
        return 'improve';
      case CreatorIntent.analyzeContent:
        return 'analyze';
      case CreatorIntent.adviseCreator:
        return 'advise';
      case CreatorIntent.genericCreate:
        return 'create';
    }
  }

  String? _extractQuotedOrTrailing(String text) {
    final quote = RegExp(r'[«"](.+?)[»"]').firstMatch(text);
    if (quote != null) return quote.group(1)?.trim();
    return null;
  }
}
