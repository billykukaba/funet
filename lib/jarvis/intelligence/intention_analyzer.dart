import 'package:funet/jarvis/action/command_registry.dart';
import 'package:funet/jarvis/agents/agent_contract.dart';

/// High-level user goal inferred by the Intelligence Layer.
enum IntentionDomain {
  navigation,
  fusion,
  creator,
  social,
  vision,
  correction,
  sensitivePublish,
  unknown,
}

class UserIntention {
  const UserIntention({
    required this.rawText,
    required this.goal,
    required this.domain,
    this.suggestedAgent,
    this.suggestedCommand,
    this.isCorrection = false,
    this.correctedFrom,
    this.confidence = 0.7,
  });

  final String rawText;
  final String goal;
  final IntentionDomain domain;
  final JarvisAgentId? suggestedAgent;
  final FunetCommandId? suggestedCommand;
  final bool isCorrection;
  final String? correctedFrom;
  final double confidence;
}

/// Understands what the user really wants (incl. corrections).
class IntentionAnalyzer {
  UserIntention analyze(
    String utterance, {
    String? previousTarget,
    String? previousUtterance,
  }) {
    final n = _normalize(utterance);

    if (_isCorrection(n)) {
      final corrected = _correctionTarget(n);
      return UserIntention(
        rawText: utterance,
        goal: 'Corriger vers $corrected',
        domain: IntentionDomain.correction,
        suggestedCommand: corrected,
        isCorrection: true,
        correctedFrom: previousTarget,
        confidence: 0.9,
      );
    }

    if (_isPublish(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Publier un contenu',
        domain: IntentionDomain.sensitivePublish,
        suggestedAgent: JarvisAgentId.creator,
        confidence: 0.85,
      );
    }

    if (_isConferenceOrFusion(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Organiser une Fusion / conférence',
        domain: IntentionDomain.fusion,
        suggestedAgent: JarvisAgentId.fusion,
        confidence: 0.88,
      );
    }

    if (_isSocialInsight(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Analyser audience / tendances publiques',
        domain: IntentionDomain.social,
        suggestedAgent: JarvisAgentId.socialKnowledge,
        confidence: 0.82,
      );
    }

    if (_isCreateContent(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Créer / préparer un contenu FUNET',
        domain: IntentionDomain.creator,
        suggestedAgent: JarvisAgentId.creator,
        confidence: 0.84,
      );
    }

    if (_isOpenFlow(n)) {
      return const UserIntention(
        rawText: '',
        goal: 'Ouvrir Flow',
        domain: IntentionDomain.navigation,
        suggestedCommand: FunetCommandId.openFlow,
        confidence: 0.9,
      ).copyWithRaw(utterance);
    }

    if (_isOpenChatOrMessages(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Voir les messages / Chat',
        domain: IntentionDomain.navigation,
        suggestedCommand: FunetCommandId.openChat,
        confidence: 0.9,
      );
    }

    if (_isOpenHome(n)) {
      return UserIntention(
        rawText: utterance,
        goal: 'Ouvrir Home',
        domain: IntentionDomain.navigation,
        suggestedCommand: FunetCommandId.openHome,
        confidence: 0.9,
      );
    }

    return UserIntention(
      rawText: utterance,
      goal: 'Demande générale',
      domain: IntentionDomain.unknown,
      confidence: 0.4,
    );
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isCorrection(String n) {
    return n.startsWith('non') ||
        n.contains('je voulais') ||
        n.contains('en fait') ||
        n.contains('plutôt') ||
        n.contains('plutot');
  }

  FunetCommandId _correctionTarget(String n) {
    if (n.contains('message') || n.contains('chat') || n.contains('messagerie')) {
      return FunetCommandId.openChat;
    }
    if (n.contains('profil') || n.contains('moi')) {
      return FunetCommandId.openProfile;
    }
    if (n.contains('home') || n.contains('accueil')) {
      return FunetCommandId.openHome;
    }
    if (n.contains('flow')) {
      return FunetCommandId.openFlow;
    }
    return FunetCommandId.openChat;
  }

  bool _isPublish(String n) {
    return n.contains('publie ce contenu') ||
        n.contains('publier ce contenu') ||
        n.contains('publie maintenant') ||
        n.contains('publier maintenant') ||
        (n.contains('publie') || n.contains('publier')) &&
            (n.contains('contenu') || n.contains('post') || n.contains('maintenant'));
  }

  bool _isConferenceOrFusion(String n) {
    return n.contains('conférence') ||
        n.contains('conference') ||
        n.contains('organiser une fusion') ||
        n.contains('organise une fusion') ||
        n.contains('prépare ma fusion') ||
        n.contains('prepare ma fusion') ||
        n.contains('prépare une fusion') ||
        n.contains('prepare une fusion') ||
        n.contains('crée une fusion') ||
        n.contains('creer une fusion') ||
        n.contains('prépare mon prochain live') ||
        n.contains('prepare mon prochain live') ||
        n.contains('prépare un live') ||
        n.contains('prepare un live');
  }

  bool _isSocialInsight(String n) {
    return n.contains('analyse mon audience') ||
        n.contains('analyser mon audience') ||
        n.contains('analyse l audience') ||
        n.contains('analyse l\'audience') ||
        n.contains('tendance') ||
        n.contains('contenus populaires') ||
        n.contains('analyse ma communauté');
  }

  bool _isCreateContent(String n) {
    return n.contains('montrer mon projet') ||
        n.contains('montre mon projet') ||
        n.contains('au monde') && n.contains('projet') ||
        n.contains('créer une publication') ||
        n.contains('creer une publication') ||
        n.contains('créer un flow') ||
        n.contains('creer un flow') ||
        n.contains('aide-moi à créer un flow') ||
        n.contains('aide moi a creer un flow') ||
        n.contains('aide-moi a créer un flow') ||
        n.contains('aide moi à créer un flow') ||
        n.contains('prépare une publication') ||
        n.contains('prepare une publication');
  }

  bool _isOpenFlow(String n) =>
      n.contains('ouvre flow') || n.contains('ouvrir flow');

  bool _isOpenChatOrMessages(String n) =>
      n.contains('ouvre chat') ||
      n.contains('mes messages') ||
      n.contains('voir mes messages');

  bool _isOpenHome(String n) =>
      n.contains('ouvre home') || n.contains('ouvrir home');
}

extension on UserIntention {
  UserIntention copyWithRaw(String raw) {
    return UserIntention(
      rawText: raw,
      goal: goal,
      domain: domain,
      suggestedAgent: suggestedAgent,
      suggestedCommand: suggestedCommand,
      isCorrection: isCorrection,
      correctedFrom: correctedFrom,
      confidence: confidence,
    );
  }
}
